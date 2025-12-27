import 'dart:io';
import 'package:FoundOne/Presentation/Screens/itemDetails/item_specific_screen.dart';
import 'package:FoundOne/Presentation/provider/post_provider.dart';
import 'package:FoundOne/services/enhanced_google_vision_service.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:FoundOne/data/Model/post_model.dart';
import 'package:FoundOne/utils/constants.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class EnhancedReverseImageSearchScreen extends ConsumerStatefulWidget {
  @override
  _EnhancedReverseImageSearchScreenState createState() =>
      _EnhancedReverseImageSearchScreenState();
}

class _EnhancedReverseImageSearchScreenState
    extends ConsumerState<EnhancedReverseImageSearchScreen>
    with TickerProviderStateMixin {
  File? _selectedImage;
  List<PostModel> _searchResults = [];
  bool _isSearching = false;
  bool _isAnalyzing = false;
  final ImagePicker _picker = ImagePicker();
  String _searchType = "Comprehensive";
  Map<String, dynamic>? _imageAnalysis;
  String _searchStatus = '';

  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  // Search type configurations
  final Map<String, Map<String, dynamic>> _searchConfigs = {
    'Comprehensive': {
      'description': 'Deep analysis with all features',
      'minScore': 0.20,
      'icon': Icons.search,
      'color': Colors.blue,
    },
    'Smart Match': {
      'description': 'AI-powered Lost ↔ Found matching',
      'minScore': 0.25,
      'icon': Icons.psychology,
      'color': Colors.purple,
    },
    'Exact Duplicate': {
      'description': 'Find identical images',
      'minScore': 0.15,
      'icon': Icons.copy,
      'color': Colors.green,
    },
    'Color Match': {
      'description': 'Focus on color similarity',
      'minScore': 0.30,
      'icon': Icons.palette,
      'color': Colors.orange,
    },
    'Shape Match': {
      'description': 'Focus on object shapes',
      'minScore': 0.25,
      'icon': Icons.category,
      'color': Colors.red,
    },
  };

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'AI Image Search',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.analytics_outlined),
            onPressed: _showAnalytics,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusBanner(),
            SizedBox(height: 10),
            Container(
              height: 20,
              padding: EdgeInsets.symmetric(horizontal: 2),
              width: double.infinity,
              decoration: BoxDecoration(
                color: DefaultColors.warningYellow.withOpacity(0.1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Row(
                children: [
                  Icon(CupertinoIcons.exclamationmark_circle, size: 11, color: const Color.fromARGB(255, 255, 128, 0),),
                  Spacer(),
                  Text(
                    textAlign: TextAlign.center,
                    "I'm still improving this feature, so it might not be perfect yet.",
                    style: TextStyle(
                      color: const Color.fromARGB(255, 255, 128, 0),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            _buildImageSelector(),
            SizedBox(height: 20),
            _buildImageAnalysisCard(),
            SizedBox(height: 20),
            _buildSearchTypeSelector(),
            SizedBox(height: 20),
            _buildSearchButton(),
            SizedBox(height: 20),
            _buildSearchProgress(),
            SizedBox(height: 20),
            _buildResults(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor.withOpacity(0.1),
            primaryColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome, color: primaryColor, size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "AI-powered reverse image search with multi-parameter analysis",
              style: TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSelector() {
    return Container(
      width: double.infinity,
      height: 320,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
        border: Border.all(
          color: _selectedImage != null ? primaryColor : Colors.grey[300]!,
          width: 2,
        ),
        gradient: _selectedImage == null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.grey[50]!, Colors.grey[100]!],
              )
            : null,
      ),
      child: _selectedImage != null
          ? Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                  child: Image.file(
                    _selectedImage!,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: IconButton(
                      onPressed: _clearImage,
                      icon: Icon(Icons.close, color: Colors.white, size: 20),
                      padding: EdgeInsets.all(8),
                      constraints: BoxConstraints(minWidth: 36, minHeight: 36),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Ready',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : InkWell(
              onTap: _showImageSourceDialog,
              borderRadius: BorderRadius.circular(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(
                      Icons.add_photo_alternate,
                      size: 48,
                      color: primaryColor,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Select Image to Search',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Upload clear images with good lighting for best results',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  _buildImageQualityExamples(),
                ],
              ),
            ),
    );
  }

  Widget _buildImageQualityExamples() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildQualityExample("assets/sample_image_2.jpg", false, "Avoid"),
        _buildQualityExample("assets/sample_image_1.jpg", true, "Perfect"),
      ],
    );
  }

  Widget _buildQualityExample(String imagePath, bool isGood, String label) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isGood ? Colors.green : Colors.red,
              width: 2,
            ),
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  width: 80,
                  height: 80,
                ),
              ),
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isGood ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isGood ? Icons.check : Icons.close,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isGood ? Colors.green : Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildImageAnalysisCard() {
    if (_imageAnalysis == null && !_isAnalyzing) return Container();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: primaryColor),
                SizedBox(width: 8),
                Text(
                  'Image Analysis',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 12),
            if (_isAnalyzing)
              _buildAnalysisProgress()
            else if (_imageAnalysis != null)
              _buildAnalysisResults(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisProgress() {
    return Column(
      children: [
        LinearProgressIndicator(
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
        ),
        SizedBox(height: 12),
        Text(
          'Analyzing image features...',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildAnalysisResults() {
    if (_imageAnalysis == null) return Container();

    List<dynamic> labels = _imageAnalysis!['labels'] ?? [];
    List<dynamic> objects = _imageAnalysis!['objects'] ?? [];
    List<String> colors = List<String>.from(
      _imageAnalysis!['colorAnalysis']?['colorNames'] ?? [],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (objects.isNotEmpty) ...[
          _buildFeatureChips('Detected Objects', objects.take(5), Colors.blue),
          SizedBox(height: 12),
        ],
        if (labels.isNotEmpty) ...[
          _buildFeatureChips('Key Features', labels.take(5), Colors.green),
          SizedBox(height: 12),
        ],
        if (colors.isNotEmpty) ...[
          _buildColorChips('Dominant Colors', colors.take(6).toList()),
          SizedBox(height: 12),
        ],
        _buildAnalysisStats(),
      ],
    );
  }

  Widget _buildFeatureChips(
    String title,
    Iterable<dynamic> items,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: items.map((item) {
            String name = item['name'] ?? item['description'] ?? '';
            double confidence = (item['confidence'] ?? 0.0) * 100;

            return Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                border: Border.all(color: color.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 4),
                  Text(
                    '${confidence.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 10,
                      color: color.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorChips(String title, List<String> colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: colors.map((color) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _getColorFromName(color).withOpacity(0.2),
                border: Border.all(color: _getColorFromName(color)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                color,
                style: TextStyle(
                  fontSize: 12,
                  color: _getColorFromName(color),
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAnalysisStats() {
    Map<String, dynamic>? complexity = _imageAnalysis?['complexityScores'];
    if (complexity == null) return Container();

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Objects', complexity['objectCount'] ?? 0),
          _buildStatItem('Labels', complexity['labelCount'] ?? 0),
          _buildStatItem('Colors', complexity['colorComplexity'] ?? 0),
          _buildStatItem('Text', complexity['textComplexity'] ?? 0),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildSearchTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search Mode',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 12),
        Container(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _searchConfigs.keys.length,
            itemBuilder: (context, index) {
              String key = _searchConfigs.keys.toList()[index];
              return _buildSearchTypeCard(key, _searchConfigs[key]!);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchTypeCard(String type, Map<String, dynamic> config) {
    bool isSelected = _searchType == type;

    return GestureDetector(
      onTap: () => setState(() => _searchType = type),
      child: Container(
        width: 140,
        margin: EdgeInsets.only(right: 12),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? config['color'].withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? config['color'] : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: config['color'].withOpacity(0.2),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(config['icon'], color: config['color'], size: 24),
            SizedBox(height: 8),
            Text(
              type,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? config['color'] : Colors.black87,
              ),
            ),
            SizedBox(height: 4),
            Text(
              config['description'],
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchButton() {
    bool canSearch = _selectedImage != null && !_isSearching && !_isAnalyzing;

    return Container(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: canSearch ? _performSearch : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: canSearch ? 4 : 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isSearching || _isAnalyzing) ...[
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
              SizedBox(width: 12),
            ] else ...[
              Icon(_searchConfigs[_searchType]!['icon'], size: 24),
              SizedBox(width: 12),
            ],
            Text(
              _isAnalyzing
                  ? 'Analyzing Image...'
                  : _isSearching
                  ? 'Searching...'
                  : 'Search $_searchType',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchProgress() {
    if (!_isSearching || _searchStatus.isEmpty) return Container();

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            AnimatedBuilder(
              animation: _progressAnimation,
              builder: (context, child) {
                return LinearProgressIndicator(
                  value: _progressAnimation.value,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                );
              },
            ),
            SizedBox(height: 12),
            Text(
              _searchStatus,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isSearching && _searchResults.isEmpty) return Container();

    if (_searchResults.isEmpty && _selectedImage != null && !_isSearching) {
      return _buildNoResultsCard();
    }

    if (_searchResults.isEmpty) return Container();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Search Results (${_searchResults.length})',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            // if (_searchResults.isNotEmpty)
            //   TextButton.icon(
            //     onPressed: _exportResults,
            //     icon: Icon(Icons.download, size: 16),
            //     label: Text('Export'),
            //     style: TextButton.styleFrom(foregroundColor: primaryColor),
            //   ),
          ],
        ),
        SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: _searchResults.length,
          separatorBuilder: (context, index) => SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _buildEnhancedResultCard(_searchResults[index], index),
        ),
      ],
    );
  }

  Widget _buildNoResultsCard() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            SizedBox(height: 16),
            Text(
              'No matches found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Try adjusting your search mode or uploading a clearer image',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSuggestionChip('Try Smart Match', Icons.psychology),
                Spacer(),
                _buildSuggestionChip('Use Color Match', Icons.palette),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String label, IconData icon) {
    return InkWell(
      onTap: () {
        setState(() {
          _searchType = label.contains('Smart') ? 'Smart Match' : 'Color Match';
        });
        _performSearch();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        decoration: BoxDecoration(
          color: primaryColor.withOpacity(0.1),
          border: Border.all(color: primaryColor.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: primaryColor),
            SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedResultCard(PostModel post, int index) {
    double score = post.similarityScore ?? 0;
    Color scoreColor = _getScoreColor(score);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetailedPostView(post),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              // Image with ranking badge
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: post.imageUrl!.isNotEmpty
                        ? Image.network(
                            post.imageUrl!,
                            width: 90,
                            height: 90,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildImagePlaceholder(90),
                          )
                        : _buildImagePlaceholder(90),
                  ),
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '#${index + 1}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 12),
              // Post details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      post.description,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        _buildCategoryChip(post.category),
                        Spacer(),
                        _buildScoreChip(score, scoreColor),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      post.formattedCreatedAt,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.broken_image,
        color: Colors.grey[400],
        size: size * 0.4,
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    Color chipColor = category == "Lost" ? Colors.red : Colors.green;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        border: Border.all(color: chipColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 12,
          color: chipColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildScoreChip(double score, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.trending_up, size: 12, color: color),
          SizedBox(width: 2),
          Text(
            '${score.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  // Helper methods and event handlers

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    if (score >= 40) return Colors.blue;
    return Colors.grey;
  }

  Color _getColorFromName(String colorName) {
    Map<String, Color> colorMap = {
      'red': Colors.red,
      'blue': Colors.blue,
      'green': Colors.green,
      'yellow': Colors.yellow,
      'orange': Colors.orange,
      'purple': Colors.purple,
      'pink': Colors.pink,
      'brown': Colors.brown,
      'black': Colors.black87,
      'white': Colors.grey[300]!,
      'gray': Colors.grey,
      'grey': Colors.grey,
    };
    return colorMap[colorName.toLowerCase()] ?? Colors.grey;
  }

  void _clearImage() {
    setState(() {
      _selectedImage = null;
      _searchResults.clear();
      _imageAnalysis = null;
      _searchStatus = '';
    });
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Select Image Source',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildImageSourceOption(
                    icon: Icons.camera_alt,
                    label: 'Camera',
                    description: 'Take a photo',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImageFromCamera();
                    },
                  ),
                  _buildImageSourceOption(
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    description: 'Choose from photos',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImageFromGallery();
                    },
                  ),
                ],
              ),
              SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String label,
    required String description,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 32, color: primaryColor),
            ),
            SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 90,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _searchResults.clear();
          _imageAnalysis = null;
        });
        _analyzeImage();
      }
    } catch (e) {
      _showErrorMessage('Error taking photo: $e');
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _searchResults.clear();
          _imageAnalysis = null;
        });
        _analyzeImage();
      }
    } catch (e) {
      _showErrorMessage('Error selecting image: $e');
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
      _imageAnalysis = null;
    });

    try {
      Map<String, dynamic> analysis =
          await EnhancedGoogleVisionService.extractAdvancedImageFeatures(
            _selectedImage!,
          );

      setState(() {
        _imageAnalysis = analysis;
      });

      _showSuccessMessage('Image analyzed successfully!');
    } catch (e) {
      _showErrorMessage('Failed to analyze image: $e');
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  Future<void> _performSearch() async {
    if (_selectedImage == null) return;

    setState(() {
      _isSearching = true;
      _searchResults.clear();
      _searchStatus = '';
    });

    _progressController.reset();
    _progressController.forward();

    try {
      // Test API connection first
      setState(() {
        _searchStatus = 'Connecting to AI services...';
      });

      bool isConnected = await EnhancedGoogleVisionService.testConnection();
      if (!isConnected) {
        throw Exception('Unable to connect to Google Vision API');
      }

      setState(() {
        _searchStatus = 'Analyzing image features...';
      });

      // Get search parameters based on type
      Map<String, dynamic> searchConfig = _searchConfigs[_searchType]!;
      double minScore = searchConfig['minScore'];
      String searchType = _mapSearchTypeToAPI(_searchType);

      setState(() {
        _searchStatus = 'Searching database for matches...';
      });

      List<PostModel> results;

      if (_searchType == 'Smart Match') {
        results = await EnhancedGoogleVisionService.smartEnhancedSearch(
          _selectedImage!,
          'Lost',
          maxResults: 20,
          minRelevanceScore: minScore,
        );
      } else {
        results = await EnhancedGoogleVisionService.enhancedSearch(
          _selectedImage!,
          maxResults: 20,
          minRelevanceScore: minScore,
          searchType: searchType,
        );
      }

      setState(() {
        _searchResults = results;
        _searchStatus = '';
      });

      _showSearchResultsMessage(results.length);
    } catch (e) {
      print('Search error: $e');
      _showErrorMessage('Search failed: ${e.toString()}');
    } finally {
      setState(() {
        _isSearching = false;
        _searchStatus = '';
      });
      _progressController.reset();
    }
  }

  String _mapSearchTypeToAPI(String searchType) {
    switch (searchType) {
      case 'Comprehensive':
        return 'comprehensive';
      case 'Smart Match':
        return 'smart';
      case 'Exact Duplicate':
        return 'exact';
      case 'Color Match':
        return 'color';
      case 'Shape Match':
        return 'shape';
      default:
        return 'comprehensive';
    }
  }

  void _showDetailedPostView(PostModel post) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.visibility, color: primaryColor),
                    SizedBox(width: 8),
                    Text(
                      'Item Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image
                      if (post.imageUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            post.imageUrl!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildImagePlaceholder(200),
                          ),
                        ),
                      SizedBox(height: 16),

                      // Title and category
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              post.title,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          _buildCategoryChip(post.category),
                        ],
                      ),
                      SizedBox(height: 12),

                      // Score
                      if (post.similarityScore != null)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _getScoreColor(
                              post.similarityScore!,
                            ).withOpacity(0.1),
                            border: Border.all(
                              color: _getScoreColor(
                                post.similarityScore!,
                              ).withOpacity(0.3),
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.analytics,
                                size: 16,
                                color: _getScoreColor(post.similarityScore!),
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Match Score: ${post.similarityScore!.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  color: _getScoreColor(post.similarityScore!),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(height: 16),

                      // Description
                      Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(post.description, style: TextStyle(fontSize: 14)),
                      SizedBox(height: 16),

                      // Contact info
                      Container(
                        padding: EdgeInsets.all(12),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Contact Information',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                            SizedBox(height: 8),
                            Text('Name: ${post.username}'),
                            Text('Phone: ${post.phoneNumber}'),
                            // Text('Posted: ${post.formattedCreatedAt}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Action buttons
              Container(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Close'),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ItemSpecificScreen(postId: post.postId, isHomePage: false,),
                            ),
                          );
                        },
                        child: Text('Contact User'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAnalytics() async {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.analytics, color: primaryColor),
                  SizedBox(width: 8),
                  Text(
                    'Search Analytics',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              SizedBox(height: 20),
              FutureBuilder<Map<String, dynamic>>(
                future: EnhancedGoogleVisionService.getSearchAnalytics(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CircularProgressIndicator();
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Text('No analytics data available');
                  }

                  Map<String, dynamic> data = snapshot.data!;

                  return Column(
                    children: [
                      _buildAnalyticsItem(
                        'Total Posts',
                        data['totalPosts'] ?? 0,
                      ),
                      _buildAnalyticsItem('Lost Items', data['lostPosts'] ?? 0),
                      _buildAnalyticsItem(
                        'Found Items',
                        data['foundPosts'] ?? 0,
                      ),
                      _buildAnalyticsItem(
                        'Processed Posts',
                        data['processedPosts'] ?? 0,
                      ),
                      _buildAnalyticsItem(
                        'Recent Posts (7d)',
                        data['recentPosts'] ?? 0,
                      ),
                      SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: (data['processingProgress'] ?? 0.0).toDouble(),
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Processing: ${((data['processingProgress'] ?? 0.0) * 100).toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsItem(String label, int value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value.toString(),
            style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
          ),
        ],
      ),
    );
  }

  void _exportResults() {
    // Implement results export functionality
    _showSuccessMessage('Export feature coming soon!');
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  void _showSearchResultsMessage(int count) {
    if (count > 0) {
      _showSuccessMessage('Found $count potential matches!');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.info, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'No matches found. Try a different search mode or image.',
                ),
              ),
              // Spacer(),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).clearSnackBars();
                },
                icon: Icon(CupertinoIcons.clear, color: Colors.white,),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }
}
