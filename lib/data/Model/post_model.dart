import 'dart:convert';

class PostModel {
  final int id;
  final String postId;
  final String username;
  final String email;
  final String phoneNumber;
  final String title;
  final String description;
  final String? imageUrl;
  final String category;
  final DateTime createdAt;
  final bool isMe;
  final String filePath;
  final String? handedTo;
  final String? properties;

  // Enhanced hash fields (supporting both naming conventions)
  final String? imageHash;
  final String? imagehash; // Duplicate for compatibility
  final String? md5Hash;
  final String? md5hash; // Duplicate for compatibility
  final String? dHash;
  final String? aHash;
  final String? wHash;
  final String? colorHash;
  final String? perceptualHashV2;

  // Enhanced image metadata (supporting both naming conventions)
  final int? imageWidth;
  final int? imagewidth; // Duplicate for compatibility
  final int? imageHeight;
  final int? imageheight; // Duplicate for compatibility
  final double? aspectRatio;
  final double? aspectratio; // Duplicate for compatibility

  // Advanced image analysis fields
  final double? brightness;
  final double? contrast;
  final double? textureComplexity;
  final int? edgeCount;
  final DateTime? lastProcessed;

  // JSON stored feature fields
  final String? advancedFeatures;
  final String? dominantColors;
  final String? edgeFeatures;
  final String? textureFeatures;
  final String? shapeFeatures;
  final String? colorHistogram;

  // Search relevance score (calculated during search)
  double? similarityScore;
  double? contextScore;

  PostModel({
    required this.id,
    required this.postId,
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.category,
    required this.createdAt,
    required this.isMe,
    required this.filePath,
    this.handedTo,
    this.properties,
    this.imageHash,
    this.imagehash,
    this.md5Hash,
    this.md5hash,
    this.dHash,
    this.aHash,
    this.wHash,
    this.colorHash,
    this.perceptualHashV2,
    this.imageWidth,
    this.imagewidth,
    this.imageHeight,
    this.imageheight,
    this.aspectRatio,
    this.aspectratio,
    this.brightness,
    this.contrast,
    this.textureComplexity,
    this.edgeCount,
    this.lastProcessed,
    this.advancedFeatures,
    this.dominantColors,
    this.edgeFeatures,
    this.textureFeatures,
    this.shapeFeatures,
    this.colorHistogram,
    this.similarityScore,
    this.contextScore,
  });

  // Helper methods to parse JSON fields safely
  Map<String, dynamic>? get advancedFeaturesMap {
    if (advancedFeatures == null || advancedFeatures!.isEmpty) return null;
    try {
      return jsonDecode(advancedFeatures!) as Map<String, dynamic>?;
    } catch (e) {
      print('Error parsing advancedFeatures: $e');
      return null;
    }
  }

  List<dynamic>? get dominantColorsList {
    if (dominantColors == null || dominantColors!.isEmpty) return null;
    try {
      return jsonDecode(dominantColors!) as List<dynamic>?;
    } catch (e) {
      print('Error parsing dominantColors: $e');
      return null;
    }
  }

  Map<String, dynamic>? get edgeFeaturesMap {
    if (edgeFeatures == null || edgeFeatures!.isEmpty) return null;
    try {
      return jsonDecode(edgeFeatures!) as Map<String, dynamic>?;
    } catch (e) {
      print('Error parsing edgeFeatures: $e');
      return null;
    }
  }

  Map<String, dynamic>? get textureFeaturesMap {
    if (textureFeatures == null || textureFeatures!.isEmpty) return null;
    try {
      return jsonDecode(textureFeatures!) as Map<String, dynamic>?;
    } catch (e) {
      print('Error parsing textureFeatures: $e');
      return null;
    }
  }

  Map<String, dynamic>? get shapeFeaturesMap {
    if (shapeFeatures == null || shapeFeatures!.isEmpty) return null;
    try {
      return jsonDecode(shapeFeatures!) as Map<String, dynamic>?;
    } catch (e) {
      print('Error parsing shapeFeatures: $e');
      return null;
    }
  }

  List<dynamic>? get colorHistogramList {
    if (colorHistogram == null || colorHistogram!.isEmpty) return null;
    try {
      return jsonDecode(colorHistogram!) as List<dynamic>?;
    } catch (e) {
      print('Error parsing colorHistogram: $e');
      return null;
    }
  }

  // Smart getters that handle both naming conventions
  String? get primaryImageHash => imageHash ?? imagehash;
  String? get primaryMD5Hash => md5Hash ?? md5hash;
  int? get primaryImageWidth => imageWidth ?? imagewidth;
  int? get primaryImageHeight => imageHeight ?? imageheight;
  double? get primaryAspectRatio => aspectRatio ?? aspectratio;

  // Convenience getters for enhanced features
  List<Map<String, dynamic>>? get extractedLabels {
    final features = advancedFeaturesMap;
    if (features == null) return null;
    try {
      return List<Map<String, dynamic>>.from(features['labels'] ?? []);
    } catch (e) {
      return null;
    }
  }

  List<Map<String, dynamic>>? get extractedObjects {
    final features = advancedFeaturesMap;
    if (features == null) return null;
    try {
      return List<Map<String, dynamic>>.from(features['objects'] ?? []);
    } catch (e) {
      return null;
    }
  }

  String? get extractedText {
    final features = advancedFeaturesMap;
    return features?['extractedText'] as String?;
  }

  List<String>? get extractedColorNames {
    final features = advancedFeaturesMap;
    if (features == null) return null;
    try {
      final colorAnalysis = features['colorAnalysis'] as Map<String, dynamic>?;
      return List<String>.from(colorAnalysis?['colorNames'] ?? []);
    } catch (e) {
      return null;
    }
  }

  bool get hasAdvancedFeatures =>
      advancedFeatures != null &&
      advancedFeatures!.isNotEmpty &&
      advancedFeatures != 'null';

  bool get isProcessed => lastProcessed != null;

  bool get hasValidImage => imageUrl != null && imageUrl!.isNotEmpty;

  // Image quality score (0.0 to 1.0)
  double get imageQualityScore {
    if (!hasValidImage) return 0.0;

    double score = 0.5; // Base score

    // Size bonus
    if (primaryImageWidth != null && primaryImageHeight != null) {
      int width = primaryImageWidth!;
      int height = primaryImageHeight!;
      if (width >= 800 && height >= 600)
        score += 0.2;
      else if (width >= 400 && height >= 300)
        score += 0.1;
    }

    // Aspect ratio bonus (reasonable ratios)
    if (primaryAspectRatio != null) {
      double ratio = primaryAspectRatio!;
      if (ratio >= 0.5 && ratio <= 2.0) score += 0.1;
    }

    // Advanced features bonus
    if (hasAdvancedFeatures) score += 0.2;

    return score.clamp(0.0, 1.0);
  }

  // Searchability score (how well this post can be found in searches)
  double get searchabilityScore {
    double score = 0.0;

    // Image quality contribution
    score += imageQualityScore * 0.4;

    // Hash availability
    if (primaryImageHash != null) score += 0.15;
    if (primaryMD5Hash != null) score += 0.10;

    // Advanced features
    if (hasAdvancedFeatures) score += 0.25;

    // Content quality
    if (title.length > 5) score += 0.05;
    if (description.length > 20) score += 0.05;

    return score.clamp(0.0, 1.0);
  }

  // Formatted date getter
  String get formattedCreatedAt {
    final day = createdAt.day.toString().padLeft(2, '0');
    final month = createdAt.month.toString().padLeft(2, '0');
    final year = createdAt.year.toString();
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');

    return '[$day/$month/$year]\n[$hour:$minute]';
  }

  // Processing status
  String get processingStatus {
    if (!isProcessed) return 'Pending';
    if (!hasAdvancedFeatures) return 'Basic';
    return 'Enhanced';
  }

  // Create PostModel from JSON
  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json["id"] ?? 0,
      postId: json["postId"] ?? "",
      username: json["username"] ?? "",
      email: json["email"] ?? "",
      phoneNumber: json["phoneNumber"] ?? "",
      title: json["title"] ?? "",
      description: json["description"] ?? "",
      imageUrl: json["imageUrl"],
      category: json["category"] ?? "",
      createdAt: DateTime.parse(
        json["createdAt"] ?? DateTime.now().toIso8601String(),
      ),
      isMe: json["isMe"] ?? false,
      filePath: json["filePath"] ?? "",
      handedTo: json["handedTo"],
      properties: json["properties"],

      // Hash fields (supporting both naming conventions)
      imageHash: json['imageHash'],
      imagehash: json['imagehash'],
      md5Hash: json['md5Hash'],
      md5hash: json['md5hash'],
      dHash: json['dHash'],
      aHash: json['aHash'],
      wHash: json['wHash'],
      colorHash: json['colorHash'],
      perceptualHashV2: json['perceptualHashV2'],

      // Image metadata (supporting both naming conventions)
      imageWidth: json['imageWidth'],
      imagewidth: json['imagewidth'],
      imageHeight: json['imageHeight'],
      imageheight: json['imageheight'],
      aspectRatio: _parseDouble(json['aspectRatio']),
      aspectratio: _parseDouble(json['aspectratio']),

      // Advanced analysis fields
      brightness: _parseDouble(json['brightness']),
      contrast: _parseDouble(json['contrast']),
      textureComplexity: _parseDouble(json['textureComplexity']),
      edgeCount: json['edgeCount'],
      lastProcessed: json['lastProcessed'] != null
          ? DateTime.parse(json['lastProcessed'])
          : null,

      // JSON stored feature fields
      advancedFeatures: _parseJsonString(json['advancedFeatures']),
      dominantColors: _parseJsonString(json['dominantColors']),
      edgeFeatures: _parseJsonString(json['edgeFeatures']),
      textureFeatures: _parseJsonString(json['textureFeatures']),
      shapeFeatures: _parseJsonString(json['shapeFeatures']),
      colorHistogram: _parseJsonString(json['colorHistogram']),

      // Search relevance score
      similarityScore:
          _parseDouble(json['similarityScore']) ??
          _parseDouble(json['relevanceScore']),
      contextScore: json['contextScore'],
    );
  }

  // Helper method to safely parse doubles
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Helper method to safely parse JSON strings
  static String? _parseJsonString(dynamic value) {
    if (value == null) return null;
    if (value is String && value.isNotEmpty && value != 'null') {
      return value;
    }
    if (value is Map || value is List) {
      try {
        return jsonEncode(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Convert PostModel to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "postId": postId,
      "username": username,
      "email": email,
      "phoneNumber": phoneNumber,
      "title": title,
      "description": description,
      "imageUrl": imageUrl,
      "category": category,
      "createdAt": createdAt.toIso8601String(),
      "isMe": isMe,
      "filePath": filePath,
      "handedTo": handedTo,
      "properties": properties,

      // Hash fields
      'imageHash': imageHash,
      'imagehash': imagehash,
      'md5Hash': md5Hash,
      'md5hash': md5hash,
      'dHash': dHash,
      'aHash': aHash,
      'wHash': wHash,
      'colorHash': colorHash,
      'perceptualHashV2': perceptualHashV2,

      // Image metadata
      'imageWidth': imageWidth,
      'imagewidth': imagewidth,
      'imageHeight': imageHeight,
      'imageheight': imageheight,
      'aspectRatio': aspectRatio,
      'aspectratio': aspectratio,

      // Advanced fields
      'brightness': brightness,
      'contrast': contrast,
      'textureComplexity': textureComplexity,
      'edgeCount': edgeCount,
      'lastProcessed': lastProcessed?.toIso8601String(),

      // JSON features
      'advancedFeatures': advancedFeatures,
      'dominantColors': dominantColors,
      'edgeFeatures': edgeFeatures,
      'textureFeatures': textureFeatures,
      'shapeFeatures': shapeFeatures,
      'colorHistogram': colorHistogram,
      'contextScore': contextScore,
    };
  }

  // Create a copy with updated fields
  PostModel copyWith({
    int? id,
    String? postId,
    String? username,
    String? email,
    String? phoneNumber,
    String? title,
    String? description,
    String? imageUrl,
    String? category,
    DateTime? createdAt,
    bool? isMe,
    String? filePath,
    String? handedTo,
    String? properties,
    String? imageHash,
    String? imagehash,
    String? md5Hash,
    String? md5hash,
    String? dHash,
    String? aHash,
    String? wHash,
    String? colorHash,
    String? perceptualHashV2,
    int? imageWidth,
    int? imagewidth,
    int? imageHeight,
    int? imageheight,
    double? aspectRatio,
    double? aspectratio,
    double? brightness,
    double? contrast,
    double? textureComplexity,
    int? edgeCount,
    DateTime? lastProcessed,
    String? advancedFeatures,
    String? dominantColors,
    String? edgeFeatures,
    String? textureFeatures,
    String? shapeFeatures,
    String? colorHistogram,
    double? similarityScore,
    double? contextScore,
  }) {
    return PostModel(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      username: username ?? this.username,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isMe: isMe ?? this.isMe,
      filePath: filePath ?? this.filePath,
      handedTo: handedTo ?? this.handedTo,
      properties: properties ?? this.properties,
      imageHash: imageHash ?? this.imageHash,
      imagehash: imagehash ?? this.imagehash,
      md5Hash: md5Hash ?? this.md5Hash,
      md5hash: md5hash ?? this.md5hash,
      dHash: dHash ?? this.dHash,
      aHash: aHash ?? this.aHash,
      wHash: wHash ?? this.wHash,
      colorHash: colorHash ?? this.colorHash,
      perceptualHashV2: perceptualHashV2 ?? this.perceptualHashV2,
      imageWidth: imageWidth ?? this.imageWidth,
      imagewidth: imagewidth ?? this.imagewidth,
      imageHeight: imageHeight ?? this.imageHeight,
      imageheight: imageheight ?? this.imageheight,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      aspectratio: aspectratio ?? this.aspectratio,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      textureComplexity: textureComplexity ?? this.textureComplexity,
      edgeCount: edgeCount ?? this.edgeCount,
      lastProcessed: lastProcessed ?? this.lastProcessed,
      advancedFeatures: advancedFeatures ?? this.advancedFeatures,
      dominantColors: dominantColors ?? this.dominantColors,
      edgeFeatures: edgeFeatures ?? this.edgeFeatures,
      textureFeatures: textureFeatures ?? this.textureFeatures,
      shapeFeatures: shapeFeatures ?? this.shapeFeatures,
      colorHistogram: colorHistogram ?? this.colorHistogram,
      similarityScore: similarityScore ?? this.similarityScore,
      contextScore: contextScore ?? this.contextScore,
    );
  }

  // Enhanced toString for debugging
  @override
  String toString() {
    return 'PostModel{id: $id, postId: $postId, title: $title, category: $category, '
        'hasAdvancedFeatures: $hasAdvancedFeatures, isProcessed: $isProcessed, '
        'qualityScore: ${imageQualityScore.toStringAsFixed(2)}, '
        'searchabilityScore: ${searchabilityScore.toStringAsFixed(2)}, '
        'similarityScore: ${similarityScore?.toStringAsFixed(2)}}'
        'contextScore: ${contextScore?.toStringAsFixed(2)}';
  }

  // Equality comparison
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PostModel) return false;
    return id == other.id && postId == other.postId;
  }

  // Hash code
  @override
  int get hashCode => id.hashCode ^ postId.hashCode;

  // Validation methods
  bool get isValid {
    return id > 0 &&
        postId.isNotEmpty &&
        title.isNotEmpty &&
        category.isNotEmpty &&
        username.isNotEmpty;
  }

  List<String> get validationErrors {
    List<String> errors = [];

    if (id <= 0) errors.add('Invalid ID');
    if (postId.isEmpty) errors.add('Missing postId');
    if (title.isEmpty) errors.add('Missing title');
    if (category.isEmpty) errors.add('Missing category');
    if (username.isEmpty) errors.add('Missing username');
    if (email.isEmpty || !email.contains('@')) errors.add('Invalid email');
    if (phoneNumber.isEmpty) errors.add('Missing phone number');
    if (!hasValidImage) errors.add('Missing or invalid image URL');

    return errors;
  }

  // Search ranking factors
  Map<String, double> get searchRankingFactors {
    return {
      'imageQuality': imageQualityScore,
      'hasHashes': (primaryImageHash != null && primaryMD5Hash != null)
          ? 1.0
          : 0.0,
      'hasAdvancedFeatures': hasAdvancedFeatures ? 1.0 : 0.0,
      'contentQuality': _calculateContentQuality(),
      'recency': _calculateRecencyScore(),
      'processingStatus': isProcessed ? 1.0 : 0.0,
    };
  }

  double _calculateContentQuality() {
    double score = 0.0;

    // Title quality
    if (title.length > 10)
      score += 0.3;
    else if (title.length > 5)
      score += 0.1;

    // Description quality
    if (description.length > 50)
      score += 0.4;
    else if (description.length > 20)
      score += 0.2;

    // Properties/additional info
    if (properties != null && properties!.length > 10) score += 0.3;

    return score.clamp(0.0, 1.0);
  }

  double _calculateRecencyScore() {
    final now = DateTime.now();
    final daysSinceCreated = now.difference(createdAt).inDays;

    if (daysSinceCreated <= 7) return 1.0;
    if (daysSinceCreated <= 30) return 0.7;
    if (daysSinceCreated <= 90) return 0.5;
    if (daysSinceCreated <= 180) return 0.3;
    return 0.1;
  }

  // Feature extraction summary
  Map<String, dynamic> get featureSummary {
    final features = advancedFeaturesMap;
    if (features == null) return {'status': 'No features available'};

    return {
      'labels': extractedLabels?.length ?? 0,
      'objects': extractedObjects?.length ?? 0,
      'colors': extractedColorNames?.length ?? 0,
      'hasText': extractedText?.isNotEmpty == true,
      'processed': isProcessed,
      'quality': imageQualityScore,
      'searchability': searchabilityScore,
    };
  }
}
