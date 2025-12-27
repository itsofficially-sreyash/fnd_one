import 'dart:developer';
import 'dart:io';
import 'package:FoundOne/data/Model/post_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:FoundOne/Presentation/provider/post_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/material.dart';
import 'package:FoundOne/Presentation/widgets/custom_text_form_field.dart';
import 'package:FoundOne/data/repositories/user_repository.dart';
import 'package:FoundOne/utils/constants.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> 
    with TickerProviderStateMixin {
  
  final supabase = Supabase.instance.client;
  UserRepository _userRepository = UserRepository();
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  TextEditingController titleController = TextEditingController();
  TextEditingController descController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController propController = TextEditingController();
  
  // Focus nodes
  final _titleFocus = FocusNode();
  final _descFocus = FocusNode();
  final _phoneNumberFocus = FocusNode();
  final _propFocus = FocusNode();
  
  // State variables
  File? _image;
  String? fileName;
  bool _isLoading = false;
  bool _isAnalyzing = false;
  String _uniqueFileName = "";
  String _postStatus = '';
  Map<String, dynamic>? _imageAnalysis;
  
  // Category selection
  String? _selectedCategory;
  final List<Map<String, dynamic>> _categories = [
    {
      'id': 'lost',
      'label': 'Lost',
      'description': 'Report an item you misplaced',
      'icon': Icons.search,
      'color': Colors.red,
    },
    {
      'id': 'found',
      'label': 'Found',
      'description': 'Share an item you discovered',
      'icon': Icons.inventory,
      'color': Colors.green,
    },
  ];

  // Animation controllers
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    loadUserData();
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
    _titleFocus.dispose();
    _descFocus.dispose();
    _phoneNumberFocus.dispose();
    _propFocus.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            // _buildStatusBanner(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle("Item Details"),
                      SizedBox(height: 16),
                      _buildTitleField(),
                      SizedBox(height: 10),
                      _buildDescriptionField(),
                      SizedBox(height: 10),
                      _buildContactField(),
                      SizedBox(height: 14),
                      _buildImageSection(),
                      SizedBox(height: 10),
                      _buildImageAnalysisCard(),
                      SizedBox(height: 10),
                      _buildPropertiesField(),
                      SizedBox(height: 14),
                      _buildCategorySelector(),
                      SizedBox(height: 10),
                      _buildPostProgress(),
                      SizedBox(height: 24),
                      _buildPostButton(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      title: Text(
        'Create Post',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(Icons.help_outline, color: Colors.grey[600]),
          onPressed: _showHelpDialog,
        ),
      ],
    );
  }

  Widget _buildStatusBanner() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
              "AI-powered duplicate detection will help find potential matches",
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.grey[800],
      ),
    );
  }

  Widget _buildTitleField() {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.title, color: primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  "Title",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                Text(
                  "max 50 chars",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            CustomTextFormField(
              textLength: 50,
              controller: titleController,
              keyboardType: TextInputType.text,
              validator: _validateTitle,
              focusNode: _titleFocus,
              helperText: "Mention the name of the item clearly",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, color: primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  "Description",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            CustomTextFormField(
              controller: descController,
              keyboardType: TextInputType.multiline,
              maxLines: 5,
              validator: _validateDesc,
              focusNode: _descFocus,
              hintText: "Describe the item, where it was lost/found, when, where to collect from etc.",
              hintStyle: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactField() {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.contact_phone, color: primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  "Contact Number",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            CustomTextFormField(
              textLength: 10,
              controller: phoneNumberController,
              keyboardType: TextInputType.phone,
              validator: _validatePhoneNumber,
              focusNode: _phoneNumberFocus,
              helperText: "Double-check your number before posting",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.add_photo_alternate, color: primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  "Item Photo",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                IconButton(
                  onPressed: _showImageTipsDialog,
                  icon: Icon(Icons.help_outline, size: 16, color: Colors.grey[600]),
                ),
              ],
            ),
            SizedBox(height: 0),
            _buildImageSelector(),
            // SizedBox(height: 16),
            // _buildImageActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSelector() {
    return Container(
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _image != null ? primaryColor : Colors.grey[300]!,
          width: 2,
        ),
        gradient: _image == null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.grey[50]!,
                  Colors.grey[100]!,
                ],
              )
            : null,
      ),
      child: _image != null
          ? Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    _image!,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: IconButton(
                      onPressed: _removeImage,
                      icon: Icon(Icons.close, color: Colors.white, size: 16),
                      padding: EdgeInsets.all(6),
                      constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'Ready',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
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
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Icon(
                        Icons.add_photo_alternate,
                        size: 32,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Add Photo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Clear images work best',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 16),
                    _buildImageQualityExamples(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildImageActions() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: OutlinedButton.icon(
            onPressed: _showImageSourceDialog,
            icon: Icon(Icons.add_a_photo, size: 18),
            label: Text("Add Photo"),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: primaryColor),
              foregroundColor: primaryColor,
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: _image != null ? _removeImage : null,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: _image != null ? Colors.red : Colors.grey[300]!),
              foregroundColor: _image != null ? Colors.red : Colors.grey,
            ),
            child: Icon(Icons.delete, size: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildImageAnalysisCard() {
    if (_imageAnalysis == null && !_isAnalyzing) return Container();

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  'Image Analysis',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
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
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisResults() {
    // Simplified analysis display for create post
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 16),
          SizedBox(width: 8),
          Text(
            'Image analyzed successfully',
            style: TextStyle(
              color: Colors.green[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertiesField() {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.list_alt, color: primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  "Additional Properties",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                Text(
                  "optional",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            CustomTextFormField(
              controller: propController,
              keyboardType: TextInputType.multiline,
              maxLines: 4,
              focusNode: _propFocus,
              hintText: "Colors, brands, distinctive marks, size, etc.",
              hintStyle: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.category, color: primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  "Category",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                IconButton(
                  onPressed: _showCategoryHelpDialog,
                  icon: Icon(Icons.help_outline, size: 16, color: Colors.grey[600]),
                ),
              ],
            ),
            SizedBox(height: 0),
            Row(
              children: _categories.map((category) {
                bool isSelected = _selectedCategory == category['id'];
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category['id'];
                      });
                    },
                    child: Container(
                      margin: EdgeInsets.only(
                        right: category['id'] == 'lost' ? 8 : 0,
                        left: category['id'] == 'found' ? 8 : 0,
                      ),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? category['color'].withOpacity(0.1) 
                            : Colors.transparent,
                        border: Border.all(
                          color: isSelected 
                              ? category['color'] 
                              : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            category['icon'],
                            color: category['color'],
                            size: 32,
                          ),
                          SizedBox(height: 8),
                          Text(
                            category['label'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isSelected 
                                  ? category['color'] 
                                  : Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            category['description'],
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostProgress() {
    if (!_isLoading || _postStatus.isEmpty) return Container();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
              _postStatus,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostButton() {
    bool canPost = !_isLoading && !_isAnalyzing && _selectedCategory != null;
    
    return Container(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: canPost ? _saveAndUpdatePostData : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: canPost ? 4 : 0,
        ),
        child: _isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Creating Post...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.publish, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Create Post',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // Helper methods for UI components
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
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isGood ? Colors.green : Colors.red,
              width: 2,
            ),
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  width: 60,
                  height: 60,
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  padding: EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: isGood ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isGood ? Icons.check : Icons.close,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: isGood ? Colors.green : Colors.red,
          ),
        ),
      ],
    );
  }

  // Dialog methods
  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
                'Add Photo',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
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
              child: Icon(
                icon,
                size: 32,
                color: primaryColor,
              ),
            ),
            SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showImageTipsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.lightbulb, color: primaryColor),
            SizedBox(width: 8),
            Text('Photo Tips'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("For best results:", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            _buildTip(Icons.wb_sunny, "Use good lighting"),
            _buildTip(Icons.center_focus_strong, "Focus on the item"),
            _buildTip(Icons.palette, "Plain background preferred"),
            _buildTip(Icons.photo_size_select_large, "Fill the frame with item"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: primaryColor),
          SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  void _showCategoryHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Category Guide'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCategoryHelp(
              "Lost", 
              Icons.search, 
              Colors.red,
              "Report an item you misplaced. Add details so others can help you find it."
            ),
            SizedBox(height: 16),
            _buildCategoryHelp(
              "Found", 
              Icons.inventory, 
              Colors.green,
              "Share an item you discovered that may belong to someone else."
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Understood'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryHelp(String title, IconData icon, Color color, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: color,
                ),
              ),
              SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.help, color: primaryColor),
            SizedBox(width: 8),
            Text('Posting Guide'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Creating effective posts:", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 12),
              _buildGuideStep("1", "Use clear, descriptive titles"),
              _buildGuideStep("2", "Include location and time details"),
              _buildGuideStep("3", "Add high-quality photos"),
              _buildGuideStep("4", "Mention distinctive features"),
              _buildGuideStep("5", "Double-check contact information"),
              SizedBox(height: 12),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideStep(String number, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  // Image picker methods
  Future<void> _pickImageFromCamera() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        _showImagePreviewDialog(File(pickedFile.path));
      }
    } catch (e) {
      _showErrorMessage('Failed to access camera. Please check permissions.');
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        _showImagePreviewDialog(File(pickedFile.path));
      }
    } catch (e) {
      _showErrorMessage('Failed to access gallery. Please check permissions.');
    }
  }

  void _showImagePreviewDialog(File imageFile) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(Icons.preview, color: primaryColor),
                    SizedBox(width: 8),
                    Text(
                      'Image Preview',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5,
                    maxWidth: MediaQuery.of(context).size.width * 0.8,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(imageFile, fit: BoxFit.contain),
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        imageFile.delete().catchError((e) {});
                      },
                      child: Text('Retake'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(color: Colors.red),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _approveImage(imageFile);
                        },
                        child: Text('Use Image', style: TextStyle(fontSize: 16),),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _approveImage(File imageFile) {
    setState(() {
      _image = imageFile;
      fileName = path.basename(imageFile.path);
    });

    _showSuccessMessage('Image selected successfully!');

    // Auto-check for similar posts after a short delay
    Future.delayed(Duration(seconds: 1), () {
      _checkForSimilarPosts();
    });
  }

  void _removeImage() {
    setState(() {
      _image = null;
      fileName = null;
      _imageAnalysis = null;
    });
  }

  // Similarity checking methods (keeping existing logic)
  Future<void> _checkForSimilarPosts() async {
    if (_image == null || _selectedCategory == null) return;

    try {
      Map<String, dynamic> searchContext = {
        'title': titleController.text.trim(),
        'description': descController.text.trim(),
        'properties': propController.text.trim(),
        'category': _selectedCategory == 'lost' ? "Lost" : "Found",
      };

      final similarPosts = await ref
          .read(postProvider)
          .performAdvancedSearch(
            _image!,
            'smart',
            category: _selectedCategory == 'lost' ? "Lost" : "Found",
            filters: {
              'category': _selectedCategory == 'lost' ? "Found" : "Lost",
            },
            minScore: 0.3,
            maxResults: 5,
          );

      if (similarPosts.isNotEmpty) {
        List<PostModel> contextFilteredPosts = _filterByContext(
          similarPosts, 
          searchContext,
        );
        
        if (contextFilteredPosts.isNotEmpty) {
          _showSimilarPostsDialog(contextFilteredPosts);
        }
      }
    } catch (e) {
      print('Error checking for similar posts: $e');
    }
  }

  List<PostModel> _filterByContext(
    List<PostModel> posts, 
    Map<String, dynamic> context,
  ) {
    List<PostModel> filtered = [];
    
    for (PostModel post in posts) {
      double contextScore = _calculatePostContextScore(post, context);
      if (contextScore > 0.2) {
        post.contextScore = contextScore;
        filtered.add(post);
      }
    }
    
    filtered.sort((a, b) {
      double scoreA = (a.similarityScore ?? 0) + (a.contextScore ?? 0) * 20;
      double scoreB = (b.similarityScore ?? 0) + (b.contextScore ?? 0) * 20;
      return scoreB.compareTo(scoreA);
    });
    
    return filtered;
  }

  double _calculatePostContextScore(PostModel post, Map<String, dynamic> context) {
    double score = 0.0;
    String postText = '${post.title} ${post.description} ${post.properties ?? ''}'.toLowerCase();
    
    List<String> contextWords = [];
    context.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        contextWords.addAll(value.toString().toLowerCase().split(RegExp(r'\s+')));
      }
    });
    
    contextWords = contextWords.where((word) => word.length > 3).toList();
    
    int matches = 0;
    for (String word in contextWords) {
      if (postText.contains(word)) {
        matches++;
      }
    }
    
    return contextWords.isNotEmpty ? (matches / contextWords.length) : 0.0;
  }

  void _showSimilarPostsDialog(List<PostModel> similarPosts) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: double.maxFinite,
          constraints: BoxConstraints(maxHeight: 500),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Potential Matches Found!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'We found ${similarPosts.length} similar posts. Check if any match your item:',
                  style: TextStyle(fontSize: 14),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: similarPosts.length,
                  itemBuilder: (context, index) {
                    final post = similarPosts[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: post.imageUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  post.imageUrl!,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(Icons.image),
                              ),
                        title: Text(post.title, style: TextStyle(fontSize: 14)),
                        subtitle: Text(
                          '${post.category} • ${post.similarityScore?.toStringAsFixed(1)}% match',
                          style: TextStyle(fontSize: 12),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          _showPostDetails(post);
                        },
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Continue Posting'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('View Details'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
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

  void _showPostDetails(PostModel post) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: BoxConstraints(maxHeight: 600),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.visibility, color: primaryColor),
                    SizedBox(width: 8),
                    Text(
                      post.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (post.imageUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            post.imageUrl!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: post.category == "Lost" 
                                  ? Colors.red[100] 
                                  : Colors.green[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              post.category,
                              style: TextStyle(
                                fontSize: 12,
                                color: post.category == "Lost" 
                                    ? Colors.red[700] 
                                    : Colors.green[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          if (post.similarityScore != null)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${post.similarityScore!.toStringAsFixed(1)}% match',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(post.description),
                      SizedBox(height: 12),
                      Text('Contact:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('${post.username} - ${post.phoneNumber}'),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _contactUser(post);
                  },
                  child: Text('Contact User'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 48),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _contactUser(PostModel post) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.contact_phone, color: primaryColor),
            SizedBox(width: 8),
            Text('Contact ${post.username}'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Phone: ${post.phoneNumber}'),
            Text('Email: ${post.email}'),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Text(
                'This could be a match for your item!',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.green[700],
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  // Validation methods
  String? _validateTitle(String? title) {
    if (title == null || title.isEmpty) {
      return "Please enter the title";
    }
    if (title.length < 3) {
      return "Title should be at least 3 characters";
    }
    return null;
  }

  String? _validateDesc(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a description';
    }
    if (value.length < 10) {
      return 'Description should be at least 10 characters';
    }
    return null;
  }

  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter your phone number";
    }
    final phoneRegex = RegExp(r'^\d{10}');
    if (!phoneRegex.hasMatch(value)) {
      return "Enter a valid phone number (10 digits)";
    }
    return null;
  }

  // Data loading and saving methods
  Future<void> loadUserData() async {
    try {
      final userProfile = await _userRepository.fetchUserData();
      if (userProfile != null) {
        setState(() {
          if (_userRepository.phoneNumber != "") {
            phoneNumberController.text = _userRepository.phoneNumber;
          }
        });
      }
    } catch (e) {
      log("Error loading user data: $e");
    }
  }

  Future<void> _saveAndUpdatePostData() async {
    if (_formKey.currentState!.validate() && _selectedCategory != null) {
      await loadUserData();
      
      setState(() {
        _isLoading = true;
        _postStatus = 'Preparing post...';
      });

      _progressController.reset();
      _progressController.forward();

      try {
        if (fileName != null) {
          setState(() {
            _postStatus = 'Uploading image...';
          });

          _uniqueFileName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
          final bytes = await _image!.readAsBytes();

          final uploadResponse = await supabase.storage
              .from("post-images")
              .uploadBinary(_uniqueFileName, bytes);

          setState(() {
            _postStatus = 'Processing image features...';
          });

          final publicUrlData = supabase.storage
              .from("post-images")
              .getPublicUrl(_uniqueFileName);

          if (publicUrlData != null) {
            setState(() {
              _postStatus = 'Creating post...';
            });

            await ref
                .read(postProvider)
                .addPostWithAdvancedFeatures(
                  _userRepository.username,
                  _userRepository.email,
                  phoneNumberController.text.trim(),
                  titleController.text.trim(),
                  descController.text.trim(),
                  propController.text.trim(),
                  publicUrlData,
                  _selectedCategory == 'lost' ? "Lost" : "Found",
                  _uniqueFileName,
                  _image,
                );

            _clearForm();
            _showSuccessMessage("Post created successfully!");
          }
        } else {
          setState(() {
            _postStatus = 'Creating post...';
          });

          await ref
              .read(postProvider)
              .addPostWithAdvancedFeatures(
                _userRepository.username,
                _userRepository.email,
                phoneNumberController.text.trim(),
                titleController.text.trim(),
                descController.text.trim(),
                propController.text.trim(),
                "",
                _selectedCategory == 'lost' ? "Lost" : "Found",
                _uniqueFileName,
                null,
              );

          _clearForm();
          _showSuccessMessage("Post created successfully!");
        }
      } catch (e) {
        print("Error creating post: $e");
        _showErrorMessage("Failed to create post. Please try again.");
      } finally {
        setState(() {
          _isLoading = false;
          _postStatus = '';
        });
        _progressController.reset();
      }
    } else if (_selectedCategory == null) {
      _showErrorMessage("Please select a category (Lost or Found)");
    }
  }

  void _clearForm() {
    titleController.clear();
    descController.clear();
    propController.clear();
    setState(() {
      _isLoading = false;
      _image = null;
      fileName = null;
      _selectedCategory = null;
      _imageAnalysis = null;
      _postStatus = '';
    });
  }

  // Message methods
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
}