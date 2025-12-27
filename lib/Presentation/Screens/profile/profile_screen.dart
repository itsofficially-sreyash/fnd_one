import 'dart:io';

import 'package:FoundOne/Presentation/Screens/my_posts/my_posts_screen.dart';
import 'package:FoundOne/Presentation/Screens/onboarding/onboarding_screen.dart';
import 'package:FoundOne/services/delete_account_service.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as path;
import 'package:FoundOne/data/Model/user_profile_model.dart';
import 'package:FoundOne/services/auth_service.dart';
import 'package:FoundOne/utils/constants.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  final bool isFromHome;
  const ProfileScreen({super.key, required this.isFromHome});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  late Future<UserProfile?> futureUserData;
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  UserProfile? userData;
  bool _isEditable = false;
  bool _readOnly = true;
  int count = 0;
  File? _image;
  String? fileName;
  String? imageUrl;
  String? filePath;
  String _uniqueFileName = "";

  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    futureUserData = fetchUserData();

    _fadeController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _fadeController.forward();
    _scaleController.forward();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneNumberController.dispose();
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter your phone number";
    }
    final phoneRegex = RegExp(r'^\d{10}$');
    if (!phoneRegex.hasMatch(value)) {
      return "Enter a valid phone number (10 digits)";
    }
    return null;
  }

  //fetch user data
  Future<UserProfile?> fetchUserData() async {
    try {
      //get current user
      final user = supabase.auth.currentUser;
      if (user == null) {
        print("No user logged in");
        return null;
      }

      //fetch user profile data using current user's email
      final response = await supabase
          .from("userProfile")
          .select()
          .eq("email", user.email!)
          .single(); //since we accept only one record

      final noOfPosts = await supabase
          .from("postDetails")
          .select()
          .eq("email", user.email!);

      final userProfile = UserProfile.fromJson(response);

      //populating the text fields with the received data
      setState(() {
        nameController.text = userProfile.userName;
        emailController.text = userProfile.email;
        phoneNumberController.text = userProfile.phoneNumber!;
        count = noOfPosts.length;
        imageUrl = userProfile.imageUrl ?? "";
        filePath = userProfile.filePath;
      });
      return userProfile;
    } catch (e) {
      print("Error fetching user data: $e");
      return null;
    }
  }

  void _pickImageFromGallery() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        _showImagePreviewDialog(File(pickedFile.path));
      } else {
        print("No image selected");
      }
    } catch (e) {
      print("Error picking image from gallery: $e");
      _showErrorSnackBar("Failed to access gallery. Please check permissions");
    }
  }

  void _showImagePreviewDialog(File imageFile) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, primaryColor.withOpacity(0.02)],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(Icons.preview, color: primaryColor),
                    SizedBox(width: 8),
                    Text(
                      "Profile Picture Preview",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.4,
                    maxWidth: MediaQuery.of(context).size.width * 0.7,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: primaryColor.withOpacity(0.2),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(imageFile, fit: BoxFit.cover),
                  ),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          imageFile.delete().catchError((e) {
                            print("Error deleting temporary file: $e");
                          });
                        },
                        icon: Icon(Icons.refresh, size: 18),
                        label: Text("Retake"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: BorderSide(color: Colors.red.withOpacity(0.3)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _approveImage(imageFile);
                        },
                        icon: Icon(Icons.check, size: 18),
                        label: Text("Use Image"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12),
                          elevation: 2,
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

  void _approveImage(File imageFile) async {
    setState(() {
      _image = imageFile;
      fileName = path.basename(imageFile.path);
    });

    _showSuccessSnackBar("Image Selected successfully");

    try {
      final currentUser = supabase.auth.currentUser;
      if (currentUser == null) {
        _showErrorSnackBar("User not authenticated");
        return;
      }

      // Get current user profile data
      final response = await supabase
          .from("userProfile")
          .select()
          .eq("email", currentUser.email!)
          .single();
      print("response: $response");

      // Generate unique filename
      if (fileName != null) {
        _uniqueFileName = "${DateTime.now().millisecondsSinceEpoch}_$fileName";
      } else {
        _uniqueFileName =
            "${DateTime.now().millisecondsSinceEpoch}_profile_image.jpg";
      }

      // Read image bytes
      final bytes = await _image!.readAsBytes();
      print("Image bytes length: ${bytes.length}");

      // Remove old image if exists
      if (response["filePath"] != null &&
          response["filePath"].toString().isNotEmpty) {
        try {
          await supabase.storage.from("profile-images").remove([
            response["filePath"].toString(),
          ]);
          print("Old image removed successfully");
        } catch (e) {
          print("Error removing old image: $e");
          // Continue with upload even if removal fails
        }
      }

      // Upload new image
      try {
        await supabase.storage
            .from("profile-images")
            .uploadBinary(_uniqueFileName, bytes);
        print("Image uploaded successfully to: $_uniqueFileName");
      } catch (uploadError) {
        print("Upload error details: $uploadError");

        // Check if it's a duplicate file error and try to update instead
        if (uploadError.toString().contains('duplicate') ||
            uploadError.toString().contains('already exists')) {
          try {
            await supabase.storage
                .from("profile-images")
                .updateBinary(_uniqueFileName, bytes);
            print("Image updated successfully");
          } catch (updateError) {
            print("Update error: $updateError");
            throw Exception("Failed to upload/update image: $updateError");
          }
        } else {
          throw Exception("Upload failed: $uploadError");
        }
      }

      // Get public URL
      final publicUrlData = supabase.storage
          .from("profile-images")
          .getPublicUrl(_uniqueFileName);
      print("Generated public URL: $publicUrlData");

      if (publicUrlData.isEmpty) {
        throw Exception("Failed to generate public URL");
      }

      // Update user profile in database
      await supabase
          .from("userProfile")
          .update({"filePath": _uniqueFileName, "imageUrl": publicUrlData})
          .eq("email", currentUser.email!);

      print("Profile updated in database");

      // Update UI state
      setState(() {
        imageUrl = publicUrlData;
        filePath = _uniqueFileName;
      });

      _showSuccessSnackBar("Successfully updated profile picture.");
    } catch (e) {
      print("Error in _approveImage: $e");
      _showErrorSnackBar("Error updating profile picture: ${e.toString()}");
    }
  }

  //save updated user data
  Future<void> saveUserData() async {
    if (_formKey.currentState == null || !_formKey.currentState!.validate()) {
      final snackBar = SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        content: AwesomeSnackbarContent(
          title: "Validation Error!",
          message: "Complete your profile!",
          contentType: ContentType.failure,
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
      return;
    }
    try {
      final user = await supabase.auth.currentUser;
      if (user == null) {
        return;
      }
      await supabase
          .from("userProfile")
          .update({
            "username": nameController.text.trim(),
            "phoneNumber": phoneNumberController.text.trim(),
          })
          .eq("email", user.email!);

      //refresh text fields
      setState(() {
        futureUserData = fetchUserData();
        _isEditable = false;
        _readOnly = true;
      });

      final snackBar = SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        content: AwesomeSnackbarContent(
          title: "Success!",
          message: "Profile updated successfully!",
          contentType: ContentType.success,
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    } catch (e) {
      print("Error saving user data: $e");
      final snackBar = SnackBar(
        content: AwesomeSnackbarContent(
          title: "Failed!",
          message: "Failed updating profile!",
          contentType: ContentType.failure,
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  // void _showDeleteAccountDialog() {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (context) => DeleteAccountDialog(
  //       onAccountDeleted: () {
  //         Navigator.of(context).pushAndRemoveUntil(
  //           MaterialPageRoute(builder: (context) => OnboardingScreen()),
  //           (route) => false,
  //         );
  //       },
  //     ),
  //   );
  // }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeleteAccountDialog(
        onAccountDeleted: () {
          // If using GoRouter, navigate like this:
          context.go('/');

          // Or clear all routes and go to onboarding:
          // context.pushReplacement('/onboarding');
        },
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
        title: "Error!",
        message: message,
        contentType: ContentType.failure,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  void _showSuccessSnackBar(String message) {
    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
        title: "Success!",
        message: message,
        contentType: ContentType.success,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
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
          Icon(Icons.account_circle, color: primaryColor, size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "Manage your profile information and account settings",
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

  Widget _buildProfileHeader(UserProfile user) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, primaryColor.withOpacity(0.02)],
          ),
        ),
        child: Column(
          children: [
            // Profile Picture Section
            GestureDetector(
              onTap: _pickImageFromGallery,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: imageUrl == ""
                          ? LinearGradient(
                              colors: [
                                primaryColor,
                                primaryColor.withOpacity(0.7),
                              ],
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.2),
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      backgroundColor: Colors.transparent,
                      backgroundImage: imageUrl == ""
                          ? null
                          : NetworkImage(imageUrl!),
                      radius: 50,
                      child: imageUrl == ""
                          ? Text(
                              user.userName.isNotEmpty
                                  ? user.userName[0].toUpperCase()
                                  : "?",
                              style: TextStyle(
                                fontSize: 32,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            // User Info
            Text(
              user.userName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryColor.withOpacity(0.2)),
              ),
              child: Text(
                "Member since ${user.shortFormattedCreatedAt}",
                style: TextStyle(
                  fontSize: 14,
                  color: primaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 16),

            // Stats
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatColumn("Posts", count.toString(), Icons.article),
                  _buildStatDivider(),
                  _buildStatColumn(
                    "Status",
                    "Active",
                    Icons.circle,
                    Colors.green,
                  ),
                  _buildStatDivider(),
                  _buildStatColumn("Type", "User", Icons.person),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(
    String label,
    String value,
    IconData icon, [
    Color? valueColor,
  ]) {
    return Column(
      children: [
        Icon(icon, color: valueColor ?? primaryColor, size: 20),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: valueColor ?? primaryColor,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(height: 40, width: 1, color: Colors.grey[300]);
  }

  Widget _buildProfileForm(UserProfile user) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, primaryColor.withOpacity(0.01)],
          ),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.edit, color: primaryColor),
                  SizedBox(width: 8),
                  Text(
                    'Profile Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              _buildEnhancedTextField(
                controller: nameController,
                label: "Full Name",
                icon: Icons.person_outline,
                readOnly: _readOnly,
              ),
              SizedBox(height: 20),
              _buildEnhancedTextField(
                controller: emailController,
                label: "Email Address",
                icon: Icons.email_outlined,
                readOnly: true,
                isDisabled: true,
              ),
              SizedBox(height: 20),
              _buildEnhancedTextField(
                controller: phoneNumberController,
                label: "Phone Number",
                icon: Icons.phone_android_outlined,
                readOnly: _readOnly,
                keyboardType: TextInputType.phone,
                validator: _validatePhoneNumber,
                maxLength: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool readOnly = false,
    bool isDisabled = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int? maxLength,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDisabled
            ? Colors.grey[50]
            : readOnly
            ? Colors.grey[25]
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: readOnly ? Colors.grey[200]! : primaryColor.withOpacity(0.3),
          width: readOnly ? 1 : 2,
        ),
        boxShadow: readOnly
            ? null
            : [
                BoxShadow(
                  color: primaryColor.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: keyboardType,
        validator: validator,
        maxLength: maxLength,
        style: TextStyle(
          fontSize: 16,
          color: isDisabled ? Colors.grey[500] : Colors.black87,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Container(
            height: 55,
            margin: EdgeInsets.only(right: 12),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          labelStyle: TextStyle(
            color: primaryColor.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: InputBorder.none,
          // contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          counterText: "",
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: (iconColor ?? primaryColor).withOpacity(0.15),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (iconColor ?? primaryColor).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor ?? primaryColor, size: 24),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: textColor ?? Colors.black87,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.isFromHome,
        title: Text(
          "Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: _isEditable ? primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryColor, width: 1),
              ),
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _isEditable = !_isEditable;
                    _readOnly = !_readOnly;
                  });
                  if (!_isEditable) {
                    saveUserData();
                  }
                },
                icon: Icon(
                  _isEditable ? Icons.save : Icons.edit,
                  size: 18,
                  color: _isEditable ? Colors.white : primaryColor,
                ),
                label: Text(
                  _isEditable ? "Save" : "Edit",
                  style: TextStyle(
                    fontSize: 14,
                    color: _isEditable ? Colors.white : primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<UserProfile?>(
        future: futureUserData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LoadingAnimationWidget.progressiveDots(
                    color: primaryColor,
                    size: 50,
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Loading profile...",
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Card(
                margin: EdgeInsets.all(20),
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red[300],
                      ),
                      SizedBox(height: 16),
                      Text(
                        "Something went wrong!",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[700],
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Unable to load profile data",
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            futureUserData = fetchUserData();
                          });
                        },
                        icon: Icon(Icons.refresh),
                        label: Text("Retry"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final user = snapshot.data!;

          return AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStatusBanner(),
                            SizedBox(height: 10),
                            _buildProfileHeader(user),
                            SizedBox(height: 10),
                            _buildProfileForm(user),
                            SizedBox(height: 10),
                            Text(
                              'Quick Actions',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                            SizedBox(height: 10),
                            _buildActionCard(
                              title: "My Posts",
                              subtitle: "$count posts created",
                              icon: CupertinoIcons.collections,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MyPostsScreen(),
                                ),
                              ),
                            ),
                            SizedBox(height: 10),
                            _buildActionCard(
                              title: "Logout",
                              subtitle: "Sign out of your account",
                              icon: Icons.logout_outlined,
                              iconColor: Colors.red[400],
                              textColor: Colors.red[700],
                              onTap: () => _showLogoutDialog(),
                            ),
                            // SizedBox(height: 10),
                            // _buildActionCard(
                            //   title: "Delete Account",
                            //   subtitle: "Delete your account permanently",
                            //   icon: CupertinoIcons.delete_solid,
                            //   iconColor: Colors.red[400],
                            //   textColor: Colors.red[700],
                            //   onTap: () => _showDeleteAccountDialog(),
                            // ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red[400]),
            SizedBox(width: 8),
            Text(
              "Confirm Logout",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          "Are you sure you want to sign out of your account?",
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () async {
              await _authService.signOut(context);
              // Navigator.pushNamed(context, "/onboarding");
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => OnboardingScreen()),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[400],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text("Logout"),
          ),
        ],
      ),
    );
  }
}
