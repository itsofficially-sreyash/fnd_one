import 'dart:async';

import 'package:flutter/material.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/gestures.dart';
import 'package:FoundOne/Presentation/Screens/auth/login_screen.dart';
import 'package:FoundOne/Presentation/widgets/custom_text_form_field.dart';
import 'package:FoundOne/data/repositories/user_repository.dart';
import 'package:FoundOne/services/auth_service.dart';
import 'package:FoundOne/utils/constants.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();
  AuthService _authService = AuthService();
  UserRepository _userRepository = UserRepository();
  List<String> _emails = [];
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isObscure = true;
  bool _isObscured = true;
  bool _isLoading = false;
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _usernameFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  // final String _fromEmail = 'foundone.pvt.ltd@gmail.com';
  // final String _fromPassword = 'isrj hocg exle tygi';
  // // final String _fromPassword = 'obxaplgvxywdlxfe';
  // final String _smtpServer = 'smtp.gmail.com';
  // // final String _smtpServer = 'smtp-mail.outlook.com';
  // final int _smtpPort = 587;

  String? _validateUsername(String? username) {
    if (username == null || username.isEmpty) {
      return "Please enter your username";
    }
    return null;
  }

  String? _validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return "Enter a valid email address (e.g., example@aitpune.edu.in)";
    }
    if (!email.contains("aitpune.edu.in")) {
      return "Enter your college ID (example@aitpune.edu.in)";
    }
    return null;
  }

  String? _validatePassword(String? pass) {
    if (pass == null || pass.isEmpty) {
      return "Please enter your password";
    }
    if (pass.length < 6) {
      return "Password should be atlease 6 digits";
    }
    return null;
  }

  String? _validateConfirmPassword(String? pass) {
    if (pass == null || pass.isEmpty) {
      return "Please re-enter your password";
    }
    if (_passwordController.text.trim() != pass) {
      return "Password doesn't match";
    }
    return null;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _usernameFocus.dispose();
    _confirmPasswordController.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  // New function to send email from your address to user's address
  // Future<void> sendWelcomeEmailFromCompany(
  //   String name,
  //   String emailId,
  //   String password,
  // ) async {
  //   try {
  //     // Configure SMTP server
  //     final smtpServer = SmtpServer(
  //       _smtpServer,
  //       port: _smtpPort,
  //       username: _fromEmail,
  //       password: _fromPassword,
  //       allowInsecure: false,
  //       ssl: false,
  //       // tlsSecure: true, // Enable TLS for Gmail
  //       ignoreBadCertificate: false,
  //     );

  //     // Create the email message
  //     final message = Message()
  //       ..from = Address(_fromEmail, 'Found One Team')
  //       ..recipients.add(emailId)
  //       ..subject = 'Welcome to Found One! Your Account Login Credentials'
  //       ..html =
  //           '''
  //         <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; background-color: #f9f9f9;">
  //           <div style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); padding: 30px; text-align: center; border-radius: 10px 10px 0 0;">
  //             <h1 style="color: white; margin: 0; font-size: 28px;">Welcome to Found One!</h1>
  //             <p style="color: #f0f0f0; margin: 10px 0 0 0; font-size: 16px;">Your account has been successfully created</p>
  //           </div>

  //           <div style="padding: 30px; background-color: white; margin: 0;">
  //             <h2 style="color: #333; margin-bottom: 20px;">Hello $name! 👋</h2>

  //             <p style="color: #666; line-height: 1.6; font-size: 16px;">
  //               Thank you for joining Found One! We're excited to have you as part of our community.
  //             </p>

  //             <div style="background: #f8f9ff; padding: 25px; border-radius: 10px; margin: 25px 0; border-left: 4px solid #667eea;">
  //               <h3 style="color: #667eea; margin-top: 0; margin-bottom: 15px;">Your Login Credentials:</h3>
  //               <p style="margin: 8px 0;"><strong>Email:</strong> $emailId</p>
  //               <p style="margin: 8px 0;"><strong>Password:</strong> $password</p>
  //             </div>

  //             <div style="background: #fff3cd; padding: 20px; border-radius: 8px; margin: 25px 0; border-left: 4px solid #ffc107;">
  //               <h4 style="color: #856404; margin-top: 0; margin-bottom: 10px;">🔒 Important Security Tips:</h4>
  //               <ul style="color: #856404; line-height: 1.6; margin: 0; padding-left: 20px;">
  //                 <li>Keep this information safe and do not share it with anyone</li>
  //                 <li>Change your password after your first login for security purposes</li>
  //                 <li>Use a strong, unique password for your account</li>
  //               </ul>
  //             </div>

  //             <p style="color: #666; font-size: 15px; line-height: 1.6;">
  //               If you face any issues or have any questions, feel free to contact our support team at
  //               <a href="mailto:foundone.pvt.ltd@gmail.com" style="color: #667eea; text-decoration: none;">foundone.pvt.ltd@gmail.com</a>
  //             </p>
  //           </div>

  //           <div style="background: #333; color: white; padding: 25px; text-align: center; font-size: 14px; border-radius: 0 0 10px 10px;">
  //             <p style="margin: 0 0 10px 0;">Best regards,<br><strong>Found One Team</strong></p>
  //             <p style="margin: 0; color: #ccc;">© 2024 Found One. All rights reserved.</p>
  //           </div>
  //         </div>
  //       ''';

  //     // Send the email
  //     final sendReport = await send(message, smtpServer);
  //     print('Email sent successfully: ${sendReport.toString()}');
  //   } catch (e) {
  //     print("Error sending welcome email: $e");
  //   }
  // }

  Future<void> _handleSignUp() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      try {
        setState(() {
          _isLoading = true;
        });

        final response = await supabase.from("userProfile").select("email");

        _emails = (response as List)
            .map((user) => user['email'] as String)
            .toList();

        if (_emails.contains(_emailController.text.trim())) {
          setState(() {
            _isLoading = false;
          });

          final snackBar = SnackBar(
            elevation: 0,
            duration: Duration(seconds: 5),
            backgroundColor: Colors.transparent,
            behavior: SnackBarBehavior.floating,
            content: AwesomeSnackbarContent(
              title: "Failed!",
              message:
                  "Email already exists. Please contiue to Sign in or check your email to confirm.",
              contentType: ContentType.failure,
            ),
          );
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
        } else {
          final result = await _authService.signUp(
            _emailController.text.trim(),
            _passwordController.text.trim(),
            _usernameController.text.trim(),
            "",
            0,
          );

          if (result == null) {
            setState(() {
              _isLoading = false;
            });

            // Show alert dialog instead of snackbar
            await showDialog(
              context: context,
              barrierDismissible: false, // User must tap button to close
              builder: (BuildContext context) {
                return AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  contentPadding: EdgeInsets.zero,
                  content: Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.blue.shade50, Colors.white],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Top icon section
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20),
                              topRight: Radius.circular(20),
                            ),
                          ),
                          child: Icon(
                            Icons.mark_email_read_rounded,
                            size: 60,
                            color: Colors.blue.shade700,
                          ),
                        ),

                        // Content section
                        Padding(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Text(
                                "Verify Your Email",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              SizedBox(height: 16),
                              Text(
                                "We've sent a verification link to:",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              SizedBox(height: 12),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.blue.shade200,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.email_outlined,
                                      color: Colors.blue.shade700,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        _emailController.text.trim(),
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.blue.shade900,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 20),
                              Container(
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.amber.shade200,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Colors.amber.shade800,
                                      size: 24,
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        "Please check your inbox and click the verification link before logging in.",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.amber.shade900,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Button section
                        Padding(
                          padding: EdgeInsets.only(
                            left: 24,
                            right: 24,
                            bottom: 24,
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => LoginScreen(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Got it!",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.check_circle_outline, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            setState(() {
              _isLoading = false;
            });
            print(result);
            final snackBar = SnackBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              duration: Duration(seconds: 10),
              behavior: SnackBarBehavior.floating,
              content: AwesomeSnackbarContent(
                title: "Failed!",
                message: "Sign Up failed: $result",
                contentType: ContentType.failure,
              ),
            );
            ScaffoldMessenger.of(context).showSnackBar(snackBar);
          }
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        print(e.toString());
        final snackBar = SnackBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          behavior: SnackBarBehavior.floating,
          content: AwesomeSnackbarContent(
            title: "Failed!",
            message: "Signup failed: Check your internet connection",
            contentType: ContentType.failure,
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
    }
  }

  Future<void> sendEmail(String emailId) async {
    final Email email = Email(
      body: '''
Hey, I have problem regarding 
''',
      subject: "Reporting issue",
      recipients: ["$emailId"],
      isHTML: false,
    );

    try {
      await FlutterEmailSender.send(email);
    } catch (e) {
      print("Error sending email: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      // appBar: AppBar(
      //   elevation: 0,
      //   forceMaterialTransparency: true,
      //   backgroundColor: Colors.transparent,
      // ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Container(
          width: size.width,
          height: size.height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.elliptical(400, 100),
                      ),
                      color: primaryColor,
                    ),
                  ),
                  Positioned(
                    top: size.height * 0.05,
                    left: size.width * 0.15,
                    child: Image.asset(
                      "assets/login_signup/logo_path.png",
                      width: size.width * 0.7,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 40, right: 40),
                child: Column(
                  children: [
                    Text(
                      "Create Account",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                        fontSize: 30,
                      ),
                    ),
                    SizedBox(height: 30),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          CustomTextFormField(
                            controller: _usernameController,
                            prefixIcon: Icon(Icons.person_2_outlined),
                            hintText: "Enter name",
                            focusNode: _usernameFocus,
                            validator: _validateUsername,
                          ),
                          SizedBox(height: 20),
                          CustomTextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icon(Icons.email_outlined),
                            hintText: "Enter email",
                            validator: _validateEmail,
                            focusNode: _emailFocus,
                          ),
                          SizedBox(height: 20),
                          CustomTextFormField(
                            controller: _passwordController,
                            prefixIcon: Icon(Icons.lock_outline),
                            hintText: "Enter password",
                            obscureText: _isObscure,
                            validator: _validatePassword,
                            focusNode: _passwordFocus,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isObscure = !_isObscure;
                                });
                              },
                              icon: _isObscure
                                  ? Icon(Icons.visibility_outlined)
                                  : Icon(Icons.visibility_off_outlined),
                            ),
                          ),
                          SizedBox(height: 20),
                          CustomTextFormField(
                            controller: _confirmPasswordController,
                            prefixIcon: Icon(Icons.lock_outline),
                            hintText: "Re-Enter password",
                            obscureText: _isObscured,
                            validator: _validateConfirmPassword,
                            focusNode: _confirmPasswordFocus,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isObscured = !_isObscured;
                                });
                              },
                              icon: _isObscured
                                  ? Icon(Icons.visibility_outlined)
                                  : Icon(Icons.visibility_off_outlined),
                            ),
                          ),
                          // SizedBox(height: 70),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 40, right: 40),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: _handleSignUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        minimumSize: Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: _isLoading
                          ? LoadingAnimationWidget.progressiveDots(
                              color: Colors.white,
                              size: 30,
                            )
                          : Text(
                              "SIGN UP",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                    SizedBox(height: 20),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "Already have an account? ",
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          TextSpan(
                            text: "Sign In",
                            style: TextStyle(fontSize: 16, color: primaryColor),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LoginScreen(),
                                ),
                              ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "Having a problem? ",
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          TextSpan(
                            text: "Contact Support",
                            style: TextStyle(fontSize: 14, color: primaryColor),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () =>
                                  sendEmail("foundone.pvt.ltd@gmail.com"),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}