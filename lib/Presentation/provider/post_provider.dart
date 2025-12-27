import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:FoundOne/services/enhanced_google_vision_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:FoundOne/data/Model/post_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PostProvider extends ChangeNotifier with WidgetsBindingObserver {
  List<PostModel> _posts = [];
  List<PostModel> allPosts = [];
  final SupabaseClient supabaseClient = Supabase.instance.client;
  bool _isInitialized = false;

  // Pagination related variables
  bool _isLoadingMore = false;
  bool _hasMorePosts = true;
  int _currentPage = 1;
  final int _postsPerPage = 10;

  // Processing tracking
  bool _isBatchProcessing = false;
  double _processingProgress = 0.0;

  //getters
  List<PostModel> get posts => _posts;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMorePosts => _hasMorePosts;
  int get currentPage => _currentPage;
  bool get isBatchProcessing => _isBatchProcessing;
  double get processingProgress => _processingProgress;

  PostProvider() {
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadPosts();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        if (!_isInitialized) {
          loadPosts();
        }
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        clearPosts();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _resetPagination() {
    _currentPage = 1;
    _hasMorePosts = true;
    _isLoadingMore = false;
  }

  /// Load posts with enhanced features
  Future<void> loadPosts() async {
    final userEmail = supabaseClient.auth.currentUser?.email;
    if (userEmail == null) return;

    try {
      _resetPagination();

      final response1 = await supabaseClient
          .from("postDetails")
          .select()
          .order("createdAt", ascending: false);

      final _allPosts = (response1 as List)
          .map((post) => PostModel.fromJson(post))
          .toList();
      allPosts = _allPosts;

      final response = await supabaseClient
          .from("postDetails")
          .select()
          .order("createdAt", ascending: false)
          .range(0, _postsPerPage - 1);

      final newPosts = (response as List)
          .map((post) => PostModel.fromJson(post))
          .toList();

      _posts = newPosts;
      _isInitialized = true;
      _hasMorePosts = newPosts.length == _postsPerPage;

      notifyListeners();
      print("Posts loaded: ${_posts.length} posts");
    } on SocketException {
      print("No internet connection");
    } on PostgrestException catch (e) {
      print("Error loading posts: $e");
    } catch (e) {
      print("Error loading the post: $e");
    }
  }

  /// Enhanced post creation with structured feature storage
  Future<void> addPostWithAdvancedFeatures(
    String username,
    String email,
    String phoneNumber,
    String title,
    String description,
    String properties,
    String imageUrl,
    String category,
    String filePath,
    File? imageFile,
  ) async {
    final userEmail = supabaseClient.auth.currentUser?.email;
    if (userEmail == null) return;

    try {
      // Prepare base post data
      Map<String, dynamic> insertData = {
        "username": username,
        "email": email,
        "phoneNumber": phoneNumber,
        "title": title,
        "description": description,
        "properties": properties,
        "imageUrl": imageUrl,
        "category": category,
        "createdAt": DateTime.now().toIso8601String(),
        "isMe": true,
        "filePath": filePath,
        "lastProcessed": DateTime.now().toIso8601String(),
      };

      // Process image if provided
      if (imageFile != null) {
        print('Extracting features from uploaded image...');

        // Extract structured features using Enhanced Google Vision
        Map<String, dynamic> features =
            await EnhancedGoogleVisionService.extractAdvancedImageFeatures(
              imageFile,
            );

        if (features.isNotEmpty && !_isEmptyFeatures(features)) {
          // Store structured features in separate columns
          insertData["extractedLabels"] = jsonEncode(features['labels'] ?? []);
          insertData["extractedObjects"] = jsonEncode(
            features['objects'] ?? [],
          );
          insertData["extractedColors"] = jsonEncode(features['colors'] ?? []);

          // Store name arrays for efficient querying
          insertData["labelNames"] = features['labelNames'] ?? [];
          insertData["objectNames"] = features['objectNames'] ?? [];
          insertData["colorNames"] = features['colorNames'] ?? [];

          // Store additional metadata
          insertData["extractedText"] = features['extractedText'] ?? '';

          // Store legacy fields for backward compatibility
          insertData["advancedFeatures"] = jsonEncode(features);
          insertData["dominantColors"] = jsonEncode(features['colors'] ?? []);

          // Extract and store image metadata
          var metadata = features['metadata'] ?? {};
          var hashes = features['hashes'] ?? {};

          insertData["imageWidth"] = metadata['width'];
          insertData["imageHeight"] = metadata['height'];
          insertData["aspectRatio"] = metadata['aspectRatio'];
          insertData["imageHash"] = hashes['perceptualHash'];
          insertData["md5Hash"] = hashes['md5'];
          insertData["dHash"] = hashes['differenceHash'];
          insertData["aHash"] = hashes['averageHash'];

          // Calculate basic metrics
          if (features['colors'] != null &&
              (features['colors'] as List).isNotEmpty) {
            insertData["brightness"] = _calculateBrightness(features['colors']);
            insertData["contrast"] = _calculateContrast(features['colors']);
          }

          print('Features extracted and structured successfully');
        } else {
          print('No meaningful features extracted from image');
        }
      }

      // Insert post into database
      final response = await supabaseClient
          .from("postDetails")
          .insert(insertData)
          .select();

      if (response.isNotEmpty) {
        final newPost = PostModel.fromJson(response.first);
        _posts.insert(0, newPost);

        // Check for potential matches after adding the post
        if (imageFile != null) {
          _scheduleMatchCheck(imageFile, category, title, description);
        }
      }

      notifyListeners();
      print("Post added with structured features successfully");
    } catch (e) {
      print("Error adding post: $e");
      rethrow;
    }
  }

  /// Schedule background match checking
  void _scheduleMatchCheck(
    File imageFile,
    String category,
    String title,
    String description,
  ) {
    Future.delayed(Duration(seconds: 2), () async {
      try {
        final matches = await performAdvancedSearch(
          imageFile,
          'smart',
          category: category,
          minScore: 0.3,
          maxResults: 5,
        );

        if (matches.isNotEmpty) {
          print('Found ${matches.length} potential matches for new post!');
          for (var match in matches) {
            print(
              '- ${match.title} (${match.similarityScore?.toStringAsFixed(1)}% match)',
            );
          }
        }
      } catch (e) {
        print('Background match check failed: $e');
      }
    });
  }

  /// Enhanced search using structured features
  Future<List<PostModel>> performAdvancedSearch(
    File queryImage,
    String searchType, {
    String? category,
    Map<String, dynamic>? filters,
    double? minScore,
    int maxResults = 15,
  }) async {
    try {
      print('Performing advanced search with type: $searchType');

      switch (searchType.toLowerCase()) {
        case 'smart':
        case 'contextual':
          return await EnhancedGoogleVisionService.smartEnhancedSearch(
            queryImage,
            category ?? 'Lost',
            maxResults: maxResults,
            minRelevanceScore: minScore ?? 0.25,
          );

        case 'comprehensive':
        case 'exact':
        case 'duplicate':
        case 'color':
        case 'shape':
          return await EnhancedGoogleVisionService.enhancedSearch(
            queryImage,
            category: category,
            maxResults: maxResults,
            minRelevanceScore: minScore ?? 0.20,
            searchType: searchType,
            additionalFilters: filters,
          );

        default:
          return await EnhancedGoogleVisionService.enhancedSearch(
            queryImage,
            maxResults: maxResults,
            minRelevanceScore: minScore ?? 0.20,
          );
      }
    } catch (e) {
      print('Error in advanced search: $e');
      return [];
    }
  }

  /// Batch process existing posts to add structured features
  Future<void> batchProcessExistingPosts({
    int batchSize = 3,
    int delayBetweenBatches = 3000,
  }) async {
    if (_isBatchProcessing) return;

    _isBatchProcessing = true;
    _processingProgress = 0.0;
    notifyListeners();

    try {
      print('Starting batch processing of existing posts...');

      // Get posts that need processing (no extracted features yet)
      final response = await supabaseClient
          .from('postDetails')
          .select('*')
          .not('imageUrl', 'is', null)
          .not('imageUrl', 'eq', '')
          .isFilter(
            'extractedLabels',
            null,
          ) // Posts without structured features
          .order('createdAt', ascending: false);

      List<dynamic> postsToProcess = response;
      int total = postsToProcess.length;

      if (total == 0) {
        print('No posts need processing');
        return;
      }

      print('Found $total posts that need processing');

      for (int i = 0; i < postsToProcess.length; i += batchSize) {
        int endIndex = (i + batchSize < postsToProcess.length)
            ? i + batchSize
            : postsToProcess.length;

        List<dynamic> batch = postsToProcess.sublist(i, endIndex);

        // Process batch
        await _processBatch(batch);

        // Update progress
        _processingProgress = (endIndex / total).clamp(0.0, 1.0);
        notifyListeners();

        print(
          'Processed ${endIndex}/$total posts (${(_processingProgress * 100).toStringAsFixed(1)}%)',
        );

        // Delay between batches
        if (endIndex < postsToProcess.length) {
          await Future.delayed(Duration(milliseconds: delayBetweenBatches));
        }
      }

      print('Batch processing completed successfully!');
    } catch (e) {
      print('Error in batch processing: $e');
    } finally {
      _isBatchProcessing = false;
      _processingProgress = 0.0;
      notifyListeners();
    }
  }

  /// Process a batch of posts
  Future<void> _processBatch(List<dynamic> batch) async {
    List<Future> futures = batch
        .map((post) => _processExistingPost(post))
        .toList();
    await Future.wait(futures, eagerError: false);
  }

  /// Process individual existing post with structured feature extraction
  Future<void> _processExistingPost(Map<String, dynamic> post) async {
    try {
      String imageUrl = post['imageUrl'] ?? '';
      if (imageUrl.isEmpty) return;

      print('Processing post: ${post['title']}');

      // Download image from URL
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(imageUrl));
      final response = await request.close();

      if (response.statusCode != 200) {
        print(
          'Failed to download image for post ${post['id']}: ${response.statusCode}',
        );
        return;
      }

      final bytes = await response.fold<List<int>>(
        <int>[],
        (previous, element) => previous..addAll(element),
      );
      final imageBytes = Uint8List.fromList(bytes);

      // Create temporary file for processing
      final tempFile = File(
        '${Directory.systemTemp.path}/temp_${post['id']}.jpg',
      );
      await tempFile.writeAsBytes(imageBytes);

      try {
        // Extract structured features
        Map<String, dynamic> features =
            await EnhancedGoogleVisionService.extractAdvancedImageFeatures(
              tempFile,
            );

        if (features.isNotEmpty && !_isEmptyFeatures(features)) {
          // Prepare structured update data
          Map<String, dynamic> updateData = {
            'extractedLabels': jsonEncode(features['labels'] ?? []),
            'extractedObjects': jsonEncode(features['objects'] ?? []),
            'extractedColors': jsonEncode(features['colors'] ?? []),
            'labelNames': features['labelNames'] ?? [],
            'objectNames': features['objectNames'] ?? [],
            'colorNames': features['colorNames'] ?? [],
            'lastProcessed': DateTime.now().toIso8601String(),
            'advancedFeatures': jsonEncode(
              features,
            ), // Keep for backward compatibility
          };

          // Add metadata if available
          var metadata = features['metadata'] ?? {};
          var hashes = features['hashes'] ?? {};

          if (metadata.isNotEmpty) {
            updateData['imageWidth'] = metadata['width'];
            updateData['imageHeight'] = metadata['height'];
            updateData['aspectRatio'] = metadata['aspectRatio'];
          }

          if (hashes.isNotEmpty) {
            updateData['imageHash'] = hashes['perceptualHash'];
            updateData['md5Hash'] = hashes['md5'];
            updateData['dHash'] = hashes['differenceHash'];
            updateData['aHash'] = hashes['averageHash'];
          }

          // Calculate basic metrics
          if (features['colors'] != null &&
              (features['colors'] as List).isNotEmpty) {
            updateData['brightness'] = _calculateBrightness(features['colors']);
            updateData['contrast'] = _calculateContrast(features['colors']);
          }

          // Update database
          await supabaseClient
              .from('postDetails')
              .update(updateData)
              .eq('id', post['id']);

          print('Successfully processed post ${post['id']}');
        } else {
          print('No meaningful features extracted for post ${post['id']}');
        }
      } finally {
        // Clean up temporary file
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      }
    } catch (e) {
      print('Error processing existing post ${post['id']}: $e');
    }
  }

  /// Calculate brightness from color data
  double _calculateBrightness(List<dynamic> colors) {
    if (colors.isEmpty) return 0.5;

    double totalBrightness = 0;
    double totalWeight = 0;

    for (var color in colors) {
      double r = (color['r'] ?? 128) / 255.0;
      double g = (color['g'] ?? 128) / 255.0;
      double b = (color['b'] ?? 128) / 255.0;
      double weight = color['pixelFraction'] ?? 0.1;

      double brightness = (0.299 * r + 0.587 * g + 0.114 * b);
      totalBrightness += brightness * weight;
      totalWeight += weight;
    }

    return totalWeight > 0 ? totalBrightness / totalWeight : 0.5;
  }

  /// Calculate contrast from color data
  double _calculateContrast(List<dynamic> colors) {
    if (colors.length < 2) return 0.5;

    double maxBrightness = 0;
    double minBrightness = 1;

    for (var color in colors) {
      double r = (color['r'] ?? 128) / 255.0;
      double g = (color['g'] ?? 128) / 255.0;
      double b = (color['b'] ?? 128) / 255.0;
      double brightness = (0.299 * r + 0.587 * g + 0.114 * b);

      maxBrightness = math.max(maxBrightness, brightness);
      minBrightness = math.min(minBrightness, brightness);
    }

    return maxBrightness - minBrightness;
  }

  /// Check if features are empty
  bool _isEmptyFeatures(Map<String, dynamic> features) {
    return (features['labelNames'] as List? ?? []).isEmpty &&
        (features['objectNames'] as List? ?? []).isEmpty &&
        (features['colorNames'] as List? ?? []).isEmpty;
  }

  /// Load more posts for pagination
  Future<void> loadMorePosts() async {
    if (_isLoadingMore || !_hasMorePosts) return;

    final userEmail = supabaseClient.auth.currentUser?.email;
    if (userEmail == null) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      _currentPage++;

      final startRange = (_currentPage - 1) * _postsPerPage;
      final endRange = startRange + _postsPerPage - 1;

      final response = await supabaseClient
          .from("postDetails")
          .select()
          .order("createdAt", ascending: false)
          .range(startRange, endRange);

      final newPosts = (response as List)
          .map((post) => PostModel.fromJson(post))
          .toList();

      if (newPosts.isNotEmpty) {
        _posts.addAll(newPosts);
        _hasMorePosts = newPosts.length == _postsPerPage;
      } else {
        _hasMorePosts = false;
      }
    } catch (e) {
      print("Error loading more posts: $e");
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Get statistics about feature processing
  Future<Map<String, dynamic>> getProcessingStatistics() async {
    try {
      final response = await supabaseClient
          .from('postDetails')
          .select('category, createdAt, extractedLabels, lastProcessed')
          .not('imageUrl', 'is', null);

      int totalPosts = response.length;
      int lostPosts = response.where((p) => p['category'] == 'Lost').length;
      int foundPosts = response.where((p) => p['category'] == 'Found').length;
      int processedPosts = response
          .where((p) => p['extractedLabels'] != null)
          .length;

      // Recent activity (last 7 days)
      DateTime weekAgo = DateTime.now().subtract(Duration(days: 7));
      int recentPosts = response.where((p) {
        try {
          DateTime postDate = DateTime.parse(p['createdAt']);
          return postDate.isAfter(weekAgo);
        } catch (e) {
          return false;
        }
      }).length;

      return {
        'totalPosts': totalPosts,
        'lostPosts': lostPosts,
        'foundPosts': foundPosts,
        'processedPosts': processedPosts,
        'unprocessedPosts': totalPosts - processedPosts,
        'recentPosts': recentPosts,
        'processingProgress': totalPosts > 0
            ? (processedPosts / totalPosts)
            : 0,
        'lastUpdated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('Error getting processing statistics: $e');
      return {};
    }
  }

  /// Delete post with cleanup
  Future<void> deletePost(int postId, String? filePath) async {
    try {
      await supabaseClient.from("postDetails").delete().eq("id", postId);

      if (filePath != null && filePath.isNotEmpty) {
        await supabaseClient.storage.from("post-images").remove([filePath]);
      }

      _posts.removeWhere((post) => post.id == postId);
      notifyListeners();

      print("Post deleted successfully");
    } catch (e) {
      print("Error deleting post: $e");
      rethrow;
    }
  }

  /// Clear posts from memory
  void clearPosts() {
    _posts.clear();
    _isInitialized = false;
    _resetPagination();
    notifyListeners();
    print("Posts cleared from memory");
  }

  /// Force refresh all posts
  Future<void> refreshPosts() async {
    await loadPosts();
  }
}

final postProvider = ChangeNotifierProvider<PostProvider>(
  (ref) => PostProvider(),
);
