import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:FoundOne/data/Model/post_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crypto/crypto.dart';

class EnhancedGoogleVisionService {
  static final String _apiKey = dotenv.env['GOOGLE_VISION_API_KEY'] ?? '';
  static const String _baseUrl = 'https://vision.googleapis.com/v1/images:annotate';
  static final SupabaseClient _supabase = Supabase.instance.client;

  // Scoring weights for different match types
  static const Map<String, double> _matchWeights = {
    'labelMatch': 0.40,
    'objectMatch': 0.35,
    'colorMatch': 0.20,
    'textMatch': 0.05,
  };

  /// Extract and structure features for database storage
  static Future<Map<String, dynamic>> extractAdvancedImageFeatures(File imageFile) async {
    try {
      if (_apiKey.isEmpty) {
        print('Google Vision API key is not configured');
        return _getEmptyFeatures();
      }

      Uint8List imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);

      Map<String, dynamic> requestBody = {
        'requests': [
          {
            'image': {'content': base64Image},
            'features': [
              {'type': 'LABEL_DETECTION', 'maxResults': 30},
              {'type': 'OBJECT_LOCALIZATION', 'maxResults': 20},
              {'type': 'TEXT_DETECTION', 'maxResults': 10},
              {'type': 'IMAGE_PROPERTIES', 'maxResults': 10},
            ],
          },
        ],
      };

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> result = jsonDecode(response.body);

        if (result['responses'] != null && result['responses'].isNotEmpty) {
          var annotations = result['responses'][0];

          if (annotations['error'] != null) {
            print('Vision API Error: ${annotations['error']}');
            return _getEmptyFeatures();
          }

          return _processAndStructureFeatures(annotations, imageBytes);
        }
      } else {
        print('Vision API HTTP Error: ${response.statusCode} - ${response.body}');
      }

      return _getEmptyFeatures();
    } catch (e) {
      print('Error extracting image features: $e');
      return _getEmptyFeatures();
    }
  }

  /// Process features into structured format for database storage
  static Map<String, dynamic> _processAndStructureFeatures(
    Map<String, dynamic> annotations,
    Uint8List imageBytes,
  ) {
    // Extract labels with confidence filtering
    List<Map<String, dynamic>> processedLabels = [];
    List<String> labelNames = [];
    
    if (annotations['labelAnnotations'] != null) {
      for (var label in annotations['labelAnnotations']) {
        double confidence = (label['score'] ?? 0.0).toDouble();
        String description = label['description'].toString().toLowerCase().trim();
        
        // Only store labels with confidence > 0.5
        if (confidence > 0.5) {
          Map<String, dynamic> labelData = {
            'name': description,
            'confidence': confidence,
            'category': _categorizeLabel(description),
            'weight': _calculateLabelWeight(description, confidence),
          };
          
          processedLabels.add(labelData);
          labelNames.add(description);
        }
      }
    }

    // Extract objects with bounding box info
    List<Map<String, dynamic>> processedObjects = [];
    List<String> objectNames = [];
    
    if (annotations['localizedObjectAnnotations'] != null) {
      for (var object in annotations['localizedObjectAnnotations']) {
        double confidence = (object['score'] ?? 0.0).toDouble();
        String name = object['name'].toString().toLowerCase().trim();
        
        // Only store objects with confidence > 0.6
        if (confidence > 0.6) {
          Map<String, dynamic> boundingBox = {};
          if (object['boundingPoly']?['normalizedVertices'] != null) {
            boundingBox = _extractBoundingBox(object['boundingPoly']['normalizedVertices']);
          }
          
          Map<String, dynamic> objectData = {
            'name': name,
            'confidence': confidence,
            'boundingBox': boundingBox,
            'prominence': _calculateObjectProminence(boundingBox, confidence),
            'category': _categorizeObject(name),
          };
          
          processedObjects.add(objectData);
          objectNames.add(name);
        }
      }
    }

    // Extract dominant colors
    List<Map<String, dynamic>> processedColors = [];
    List<String> colorNames = [];
    
    if (annotations['imagePropertiesAnnotation']?['dominantColors']?['colors'] != null) {
      var colors = annotations['imagePropertiesAnnotation']['dominantColors']['colors'];
      
      for (var color in colors.take(8)) {
        var rgb = color['color'];
        int r = (rgb['red'] ?? 0).round();
        int g = (rgb['green'] ?? 0).round();
        int b = (rgb['blue'] ?? 0).round();
        double pixelFraction = (color['pixelFraction'] ?? 0.0).toDouble();
        double score = (color['score'] ?? 0.0).toDouble();

        // Only store significant colors (pixel fraction > 0.05)
        if (pixelFraction > 0.05) {
          String colorName = _getAdvancedColorName(r, g, b);
          
          Map<String, dynamic> colorData = {
            'r': r,
            'g': g,
            'b': b,
            'hex': '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}',
            'name': colorName,
            'pixelFraction': pixelFraction,
            'score': score,
            'hsl': _rgbToHsl(r, g, b),
          };
          
          processedColors.add(colorData);
          if (colorName.isNotEmpty && !colorNames.contains(colorName)) {
            colorNames.add(colorName);
          }
        }
      }
    }

    // Extract text content
    String extractedText = '';
    if (annotations['textAnnotations'] != null && annotations['textAnnotations'].isNotEmpty) {
      extractedText = annotations['textAnnotations'][0]['description']?.toString()?.toLowerCase() ?? '';
      extractedText = _cleanExtractedText(extractedText);
    }

    return {
      'labels': processedLabels,
      'objects': processedObjects, 
      'colors': processedColors,
      'labelNames': labelNames,
      'objectNames': objectNames,
      'colorNames': colorNames,
      'extractedText': extractedText,
      'metadata': _extractImageMetadata(imageBytes),
      'hashes': _generateMultipleHashes(imageBytes),
      'processedAt': DateTime.now().toIso8601String(),
    };
  }

  /// Enhanced search with direct database matching
  static Future<List<PostModel>> enhancedSearch(
    File queryImage, {
    String? category,
    int maxResults = 15,
    double minRelevanceScore = 0.20,
    String searchType = 'comprehensive',
    Map<String, dynamic>? additionalFilters,
  }) async {
    try {
      print('Starting enhanced search with type: $searchType');

      // Extract features from query image
      Map<String, dynamic> queryFeatures = await extractAdvancedImageFeatures(queryImage);

      if (_isEmptyFeatures(queryFeatures)) {
        print('No meaningful features extracted from query image');
        return await _fallbackSearch(category, maxResults);
      }

      List<String> queryLabelNames = List<String>.from(queryFeatures['labelNames'] ?? []);
      List<String> queryObjectNames = List<String>.from(queryFeatures['objectNames'] ?? []);
      List<String> queryColorNames = List<String>.from(queryFeatures['colorNames'] ?? []);

      print('Query features - Labels: ${queryLabelNames.length}, Objects: ${queryObjectNames.length}, Colors: ${queryColorNames.length}');

      // Build efficient database query using array overlaps
      // Build simpler database query without array operators
dynamic query = _supabase
    .from('postDetails')
    .select('*')
    .not('imageUrl', 'is', null)
    .not('imageUrl', 'eq', '')
    .order('createdAt', ascending: false);

// Apply category filter for smart search
if (category != null && (searchType == 'smart' || searchType == 'contextual')) {
  String targetCategory = category == "Lost" ? "Found" : "Lost";
  query = query.eq('category', targetCategory);
}

// Get more candidates and filter in memory instead of complex DB queries
final response = await query.limit(200); // Increase limit for better matching

      // Use database array functions for efficient matching

      // final response = await query.limit(100); // Get candidates
      print('Retrieved ${response.length} candidate posts from database');

      // Score each post using direct feature comparison
      List<Map<String, dynamic>> scoredPosts = [];

      for (var post in response) {
        double relevanceScore = _calculateDirectMatchScore(
          queryFeatures,
          post,
          searchType: searchType,
        );

        if (relevanceScore >= minRelevanceScore) {
          Map<String, dynamic> postWithScore = Map.from(post);
          postWithScore['relevanceScore'] = relevanceScore;
          postWithScore['similarityScore'] = relevanceScore * 100;
          scoredPosts.add(postWithScore);
        }
      }

      // Sort by relevance score
      scoredPosts.sort((a, b) => b['relevanceScore'].compareTo(a['relevanceScore']));

      final results = scoredPosts
          .take(maxResults)
          .map((post) => PostModel.fromJson(post))
          .toList();

      print('Returning ${results.length} results after scoring');
      _logSearchResults(results);

      return results;
    } catch (e) {
      print('Error in enhanced search: $e');
      return [];
    }
  }

  /// Calculate match score using direct database comparisons
  static double _calculateDirectMatchScore(
    Map<String, dynamic> queryFeatures,
    Map<String, dynamic> post, {
    String searchType = 'comprehensive',
  }) {
    double totalScore = 0.0;

    // Extract stored features from database
    List<String> postLabelNames = _getStringArrayFromDB(post['labelNames']);
    List<String> postObjectNames = _getStringArrayFromDB(post['objectNames']);
    List<String> postColorNames = _getStringArrayFromDB(post['colorNames']);

    List<String> queryLabelNames = List<String>.from(queryFeatures['labelNames'] ?? []);
    List<String> queryObjectNames = List<String>.from(queryFeatures['objectNames'] ?? []);
    List<String> queryColorNames = List<String>.from(queryFeatures['colorNames'] ?? []);

    // Calculate label matching score
    double labelScore = _calculateArrayOverlapScore(queryLabelNames, postLabelNames);
    totalScore += labelScore * _matchWeights['labelMatch']!;

    // Calculate object matching score  
    double objectScore = _calculateArrayOverlapScore(queryObjectNames, postObjectNames);
    totalScore += objectScore * _matchWeights['objectMatch']!;

    // Calculate color matching score
    double colorScore = _calculateArrayOverlapScore(queryColorNames, postColorNames);
    totalScore += colorScore * _matchWeights['colorMatch']!;

    // Calculate text matching score (from post title, description, properties)
    String postText = '${post['title'] ?? ''} ${post['description'] ?? ''} ${post['properties'] ?? ''}'.toLowerCase();
    String queryText = queryFeatures['extractedText'] ?? '';
    double textScore = _calculateTextMatchScore(queryText, postText);
    totalScore += textScore * _matchWeights['textMatch']!;

    // Apply detailed feature scoring if available
    if (post['extractedLabels'] != null) {
      totalScore += _calculateDetailedLabelScore(queryFeatures['labels'] ?? [], post['extractedLabels']);
    }

    if (post['extractedObjects'] != null) {
      totalScore += _calculateDetailedObjectScore(queryFeatures['objects'] ?? [], post['extractedObjects']);
    }

    if (post['extractedColors'] != null) {
      totalScore += _calculateDetailedColorScore(queryFeatures['colors'] ?? [], post['extractedColors']);
    }

    // Apply search type modifiers
    totalScore = _applySearchTypeModifiers(totalScore, searchType);

    return math.min(totalScore, 1.0);
  }

  /// Calculate overlap score between two arrays
  static double _calculateArrayOverlapScore(List<String> array1, List<String> array2) {
    if (array1.isEmpty || array2.isEmpty) return 0.0;

    Set<String> set1 = array1.toSet();
    Set<String> set2 = array2.toSet();
    
    int intersection = set1.intersection(set2).length;
    int union = set1.union(set2).length;
    
    // Jaccard similarity coefficient
    return union > 0 ? (intersection / union) : 0.0;
  }

  /// Calculate detailed label score using confidence weights
  static double _calculateDetailedLabelScore(List<dynamic> queryLabels, dynamic postLabelsJson) {
    if (queryLabels.isEmpty) return 0.0;

    try {
      List<dynamic> postLabels = postLabelsJson is String 
          ? jsonDecode(postLabelsJson)
          : postLabelsJson ?? [];

      if (postLabels.isEmpty) return 0.0;

      double score = 0.0;
      double maxPossibleScore = 0.0;

      for (var queryLabel in queryLabels) {
        String queryName = queryLabel['name'] ?? '';
        double queryWeight = queryLabel['weight'] ?? 0.5;
        maxPossibleScore += queryWeight;

        // Find best matching label in post
        double bestMatch = 0.0;
        for (var postLabel in postLabels) {
          String postName = postLabel['name'] ?? '';
          double postConfidence = postLabel['confidence'] ?? 0.0;

          if (queryName == postName) {
            bestMatch = math.max(bestMatch, postConfidence);
          } else if (_areLabelsSimilar(queryName, postName)) {
            bestMatch = math.max(bestMatch, postConfidence * 0.7);
          }
        }

        score += queryWeight * bestMatch;
      }

      return maxPossibleScore > 0 ? (score / maxPossibleScore) * 0.3 : 0.0; // Weight detailed scoring
    } catch (e) {
      print('Error in detailed label scoring: $e');
      return 0.0;
    }
  }

  /// Calculate detailed object score using prominence
  static double _calculateDetailedObjectScore(List<dynamic> queryObjects, dynamic postObjectsJson) {
    if (queryObjects.isEmpty) return 0.0;

    try {
      List<dynamic> postObjects = postObjectsJson is String 
          ? jsonDecode(postObjectsJson)
          : postObjectsJson ?? [];

      if (postObjects.isEmpty) return 0.0;

      double score = 0.0;
      double maxPossibleScore = 0.0;

      for (var queryObject in queryObjects) {
        String queryName = queryObject['name'] ?? '';
        double queryProminence = queryObject['prominence'] ?? 0.5;
        maxPossibleScore += queryProminence;

        // Find best matching object in post
        double bestMatch = 0.0;
        for (var postObject in postObjects) {
          String postName = postObject['name'] ?? '';
          double postProminence = postObject['prominence'] ?? 0.0;

          if (queryName == postName) {
            bestMatch = math.max(bestMatch, postProminence);
          } else if (_areObjectsSimilar(queryName, postName)) {
            bestMatch = math.max(bestMatch, postProminence * 0.8);
          }
        }

        score += queryProminence * bestMatch;
      }

      return maxPossibleScore > 0 ? (score / maxPossibleScore) * 0.25 : 0.0;
    } catch (e) {
      print('Error in detailed object scoring: $e');
      return 0.0;
    }
  }

  /// Calculate detailed color score using color distance
  static double _calculateDetailedColorScore(List<dynamic> queryColors, dynamic postColorsJson) {
    if (queryColors.isEmpty) return 0.0;

    try {
      List<dynamic> postColors = postColorsJson is String 
          ? jsonDecode(postColorsJson)
          : postColorsJson ?? [];

      if (postColors.isEmpty) return 0.0;

      double score = 0.0;
      int significantMatches = 0;

      for (var queryColor in queryColors.take(5)) {
        int qR = queryColor['r'] ?? 0;
        int qG = queryColor['g'] ?? 0;
        int qB = queryColor['b'] ?? 0;
        double qFraction = queryColor['pixelFraction'] ?? 0.0;

        for (var postColor in postColors.take(5)) {
          int pR = postColor['r'] ?? 0;
          int pG = postColor['g'] ?? 0;
          int pB = postColor['b'] ?? 0;
          double pFraction = postColor['pixelFraction'] ?? 0.0;

          double colorDistance = _calculateColorDistance(qR, qG, qB, pR, pG, pB);
          
          if (colorDistance < 50) { // Similar colors
            double similarity = 1.0 - (colorDistance / 50.0);
            double weight = (qFraction + pFraction) / 2.0;
            score += similarity * weight;
            significantMatches++;
            break; // Move to next query color
          }
        }
      }

      return math.min(score * 0.15, 0.15); // Cap color contribution
    } catch (e) {
      print('Error in detailed color scoring: $e');
      return 0.0;
    }
  }

  /// Calculate color distance in RGB space
  static double _calculateColorDistance(int r1, int g1, int b1, int r2, int g2, int b2) {
    return math.sqrt(
      math.pow(r1 - r2, 2) + math.pow(g1 - g2, 2) + math.pow(b1 - b2, 2)
    );
  }

  /// Check if labels are similar using synonyms
  static bool _areLabelsSimilar(String label1, String label2) {
    Map<String, List<String>> synonymGroups = {
      'phone': ['mobile phone', 'smartphone', 'cell phone', 'device'],
      'computer': ['laptop computer', 'notebook', 'pc', 'laptop'],
      'bag': ['handbag', 'backpack', 'purse', 'tote'],
      'watch': ['wristwatch', 'timepiece', 'smartwatch'],
      'glasses': ['sunglasses', 'eyewear', 'spectacles'],
      'car': ['vehicle', 'automobile', 'sedan', 'suv'],
      'key': ['keys', 'keychain', 'house key', 'car key'],
    };

    for (var synonyms in synonymGroups.values) {
      if (synonyms.contains(label1) && synonyms.contains(label2)) {
        return true;
      }
    }

    return false;
  }

  /// Check if objects are similar
  static bool _areObjectsSimilar(String object1, String object2) {
    return _areLabelsSimilar(object1, object2); // Reuse label similarity logic
  }

  /// Text matching score
  static double _calculateTextMatchScore(String queryText, String postText) {
    if (queryText.isEmpty) return 0.0;

    List<String> queryWords = queryText
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 2)
        .map((word) => word.toLowerCase())
        .toList();

    if (queryWords.isEmpty) return 0.0;

    double score = 0.0;
    for (String word in queryWords.take(5)) {
      if (postText.contains(word)) {
        score += 0.2;
      }
    }

    return math.min(score, 1.0);
  }

  /// Smart search with enhanced category matching
  static Future<List<PostModel>> smartEnhancedSearch(
    File queryImage,
    String searchCategory, {
    int maxResults = 15,
    double minRelevanceScore = 0.25,
  }) async {
    try {
      String targetCategory = searchCategory == "Lost" ? "Found" : "Lost";

      List<PostModel> results = await enhancedSearch(
        queryImage,
        category: searchCategory,
        maxResults: maxResults * 2,
        minRelevanceScore: minRelevanceScore * 0.8,
        searchType: 'smart',
      );

      // Apply smart search bonuses
      for (var post in results) {
        if (post.category == targetCategory) {
          post.similarityScore = (post.similarityScore ?? 0) * 1.2;
        }

        // Recent posts bonus
        if (post.createdAt.isAfter(DateTime.now().subtract(Duration(days: 7)))) {
          post.similarityScore = (post.similarityScore ?? 0) * 1.1;
        }
      }

      // Re-sort and limit results
      results.sort((a, b) => (b.similarityScore ?? 0).compareTo(a.similarityScore ?? 0));
      return results.take(maxResults).toList();
    } catch (e) {
      print('Error in smart enhanced search: $e');
      return [];
    }
  }

  // Helper methods

  static List<String> _getStringArrayFromDB(dynamic dbArray) {
    if (dbArray == null) return [];
    
    if (dbArray is List) {
      return dbArray.map((item) => item.toString()).toList();
    }
    
    if (dbArray is String) {
      // Handle PostgreSQL array format like {item1,item2,item3}
      String cleaned = dbArray.replaceAll(RegExp(r'[{}"]'), '');
      if (cleaned.isEmpty) return [];
      return cleaned.split(',').map((item) => item.trim()).toList();
    }
    
    return [];
  }

  static double _applySearchTypeModifiers(double baseScore, String searchType) {
    switch (searchType.toLowerCase()) {
      case 'exact':
      case 'duplicate':
        return baseScore * 1.0; // No modification for exact search
      case 'smart':
      case 'contextual':
        return baseScore * 1.15; // Slight boost for smart search
      case 'color':
        return baseScore * 1.1; // Boost color-focused search
      case 'shape':
        return baseScore * 1.05; // Slight boost for shape search
      default:
        return baseScore;
    }
  }

  static String _categorizeLabel(String label) {
    Map<String, List<String>> categories = {
      'electronics': ['phone', 'laptop', 'computer', 'tablet', 'device', 'electronic', 'technology'],
      'clothing': ['shirt', 'jacket', 'dress', 'pants', 'clothing', 'apparel', 'fabric'],
      'accessories': ['bag', 'watch', 'glasses', 'jewelry', 'accessory'],
      'vehicles': ['car', 'bike', 'bicycle', 'motorcycle', 'vehicle'],
      'documents': ['document', 'paper', 'card', 'license', 'certificate'],
      'personal': ['key', 'wallet', 'purse', 'personal'],
    };

    for (String category in categories.keys) {
      if (categories[category]!.any((keyword) => label.contains(keyword))) {
        return category;
      }
    }
    return 'general';
  }

  static String _categorizeObject(String objectName) {
    return _categorizeLabel(objectName);
  }

  static double _calculateLabelWeight(String label, double confidence) {
    double specificityBonus = _calculateSpecificityScore(label);
    return confidence * (0.6 + specificityBonus * 0.4);
  }

  static double _calculateSpecificityScore(String label) {
    List<String> genericTerms = ['object', 'thing', 'item', 'product', 'material'];
    
    if (genericTerms.any((term) => label.contains(term))) {
      return 0.2;
    }

    if (label.split(' ').length > 1) {
      return 0.8; // Multi-word labels are more specific
    }

    return 0.5;
  }

  static double _calculateObjectProminence(Map<String, dynamic>? boundingBox, double confidence) {
    if (boundingBox == null || boundingBox.isEmpty) return confidence;

    double area = (boundingBox['width'] ?? 0.0) * (boundingBox['height'] ?? 0.0);
    return confidence * (0.7 + area * 0.3);
  }

  static Map<String, dynamic> _extractBoundingBox(List<dynamic> vertices) {
    if (vertices.length < 2) return {};

    double minX = 1.0, minY = 1.0, maxX = 0.0, maxY = 0.0;

    for (var vertex in vertices) {
      double x = (vertex['x'] ?? 0.0).toDouble();
      double y = (vertex['y'] ?? 0.0).toDouble();

      minX = math.min(minX, x);
      minY = math.min(minY, y);
      maxX = math.max(maxX, x);
      maxY = math.max(maxY, y);
    }

    return {
      'x': minX,
      'y': minY, 
      'width': maxX - minX,
      'height': maxY - minY,
    };
  }

  static String _getAdvancedColorName(int r, int g, int b) {
    Map<String, List<int>> colorRanges = {
      'red': [255, 0, 0], 'pink': [255, 192, 203], 'orange': [255, 165, 0],
      'yellow': [255, 255, 0], 'green': [0, 128, 0], 'blue': [0, 0, 255],
      'purple': [128, 0, 128], 'brown': [165, 42, 42], 'black': [0, 0, 0],
      'white': [255, 255, 255], 'gray': [128, 128, 128], 'silver': [192, 192, 192],
    };

    String bestMatch = '';
    double minDistance = double.infinity;

    for (String colorName in colorRanges.keys) {
      List<int> targetRgb = colorRanges[colorName]!;
      double distance = math.sqrt(
        math.pow(r - targetRgb[0], 2) +
        math.pow(g - targetRgb[1], 2) +
        math.pow(b - targetRgb[2], 2),
      );

      if (distance < minDistance && distance < 80) {
        minDistance = distance;
        bestMatch = colorName;
      }
    }

    return bestMatch;
  }

  static Map<String, double> _rgbToHsl(int r, int g, int b) {
    double rNorm = r / 255.0;
    double gNorm = g / 255.0;
    double bNorm = b / 255.0;

    double max = math.max(rNorm, math.max(gNorm, bNorm));
    double min = math.min(rNorm, math.min(gNorm, bNorm));
    double h = 0, s = 0, l = (max + min) / 2;

    if (max != min) {
      double d = max - min;
      s = l > 0.5 ? d / (2 - max - min) : d / (max + min);

      if (max == rNorm) {
        h = (gNorm - bNorm) / d + (gNorm < bNorm ? 6 : 0);
      } else if (max == gNorm) {
        h = (bNorm - rNorm) / d + 2;
      } else if (max == bNorm) {
        h = (rNorm - gNorm) / d + 4;
      }
      h /= 6;
    }

    return {'hue': h * 360, 'saturation': s, 'lightness': l};
  }

  static String _cleanExtractedText(String text) {
    return text
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static Map<String, dynamic> _extractImageMetadata(Uint8List imageBytes) {
    return {
      'fileSize': imageBytes.length,
      'aspectRatio': 1.0, // Would be calculated from actual dimensions
      'width': 800, // Would be extracted from image headers
      'height': 600, // Would be extracted from image headers
    };
  }

  static Map<String, String> _generateMultipleHashes(Uint8List imageBytes) {
    return {
      'md5': md5.convert(imageBytes).toString(),
      'perceptualHash': _generatePerceptualHash(imageBytes),
      'averageHash': _generateAverageHash(imageBytes),
      'differenceHash': _generateDifferenceHash(imageBytes),
    };
  }

  static String _generatePerceptualHash(Uint8List imageBytes) {
    try {
      var checksum = imageBytes.fold(0, (sum, byte) => sum + byte) % 65536;
      return checksum.toRadixString(16).padLeft(4, '0').toString() * 4;
    } catch (e) {
      return md5.convert(imageBytes).toString().substring(0, 16);
    }
  }

  static String _generateAverageHash(Uint8List imageBytes) {
    var hash = sha256.convert(imageBytes).toString();
    return hash.substring(16, 32);
  }

  static String _generateDifferenceHash(Uint8List imageBytes) {
    var hash = sha256.convert(imageBytes).toString();
    return hash.substring(32, 48);
  }

  static Map<String, dynamic> _getEmptyFeatures() {
    return {
      'labels': [],
      'objects': [],
      'colors': [],
      'labelNames': [],
      'objectNames': [],
      'colorNames': [],
      'extractedText': '',
      'metadata': {},
      'hashes': {},
    };
  }

  static bool _isEmptyFeatures(Map<String, dynamic> features) {
    return (features['labelNames'] as List? ?? []).isEmpty &&
        (features['objectNames'] as List? ?? []).isEmpty &&
        (features['colorNames'] as List? ?? []).isEmpty;
  }

  /// Fallback search when no features extracted
  static Future<List<PostModel>> _fallbackSearch(String? category, int maxResults) async {
    try {
      dynamic query = _supabase
          .from('postDetails')
          .select('*')
          .not('imageUrl', 'is', null)
          .not('imageUrl', 'eq', '')
          .order('createdAt', ascending: false)
          .limit(maxResults);

      if (category != null) {
        String targetCategory = category == "Lost" ? "Found" : "Lost";
        query = query.eq('category', targetCategory);
      }

      final response = await query;
      return (response as List).map((post) => PostModel.fromJson(post)).toList();
    } catch (e) {
      print('Error in fallback search: $e');
      return [];
    }
  }

  static void _logSearchResults(List<PostModel> results) {
    print('=== SEARCH RESULTS ===');
    for (int i = 0; i < results.length; i++) {
      var result = results[i];
      print('${i + 1}. ${result.title}');
      print('   Category: ${result.category}');
      print('   Score: ${result.similarityScore?.toStringAsFixed(1)}%');
      print('---');
    }
    print('======================');
  }

  /// Test API connection
  static Future<bool> testConnection() async {
    try {
      if (_apiKey.isEmpty) {
        print('Google Vision API key is not configured');
        return false;
      }

      Map<String, dynamic> testRequest = {
        'requests': [
          {
            'image': {'content': base64Encode(Uint8List.fromList([]))},
            'features': [{'type': 'LABEL_DETECTION', 'maxResults': 1}],
          },
        ],
      };

      final response = await http
          .post(
            Uri.parse('$_baseUrl?key=$_apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(testRequest),
          )
          .timeout(Duration(seconds: 10));

      bool isWorking = response.statusCode == 200 || response.statusCode == 400;
      print('API Connection Test: ${isWorking ? 'SUCCESS' : 'FAILED'} (${response.statusCode})');
      return isWorking;
    } catch (e) {
      print('API Test Error: $e');
      return false;
    }
  }

  /// Get search analytics
  static Future<Map<String, dynamic>> getSearchAnalytics() async {
    try {
      final response = await _supabase
          .from('postDetails')
          .select('category, createdAt, extractedLabels, lastProcessed')
          .not('imageUrl', 'is', null);

      int totalPosts = response.length;
      int lostPosts = response.where((p) => p['category'] == 'Lost').length;
      int foundPosts = response.where((p) => p['category'] == 'Found').length;
      int processedPosts = response.where((p) => p['extractedLabels'] != null).length;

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
        'recentPosts': recentPosts,
        'processingProgress': totalPosts > 0 ? (processedPosts / totalPosts) : 0,
        'lastUpdated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('Error getting search analytics: $e');
      return {};
    }
  }
}