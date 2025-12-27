import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FoundOne/Presentation/Screens/Home_Screen/main_screen.dart';
import 'package:FoundOne/Presentation/Screens/auth/signup_screen.dart';
import 'package:FoundOne/Presentation/widgets/custom_text_form_field.dart';
import 'package:FoundOne/services/auth_service.dart';
import 'package:FoundOne/utils/constants.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  AuthService _authService = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isObscure = true;
  bool _isLoading = false;
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  String? _validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return "Enter a valid email address (e.g., example@email.com)";
    }
  }

  String? _validatePassword(String? pass) {
    if (pass == null || pass.isEmpty) {
      return "Please enter your password";
    }
    if (pass.length < 6) {
      return "Password should be atlease 6 digits";
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      try {
        setState(() {
          _isLoading = true;
        });
        final result = await _authService.signIn(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        if (result == null) {
          setState(() {
            _isLoading = false;
          });
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => MainScreen()),
          );
        } else {
          setState(() {
            _isLoading = false;
          });
          final snackBar = SnackBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            behavior: SnackBarBehavior.floating,
            content: AwesomeSnackbarContent(
              title: "Failed!",
              message:
                  "Sign In failed: Invalid Credentials or Check your internet connection",
              contentType: ContentType.failure,
            ),
          );
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        print(e.toString());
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
                      "Welcome Back",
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
                            controller: _emailController,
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
                            keyboardType: TextInputType.text,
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
                          SizedBox(height: 10),
                          // Align(
                          //   alignment: Alignment.centerRight,
                          //   child: TextButton(
                          //     onPressed: () {
                          //       Navigator.push(
                          //         context,
                          //         MaterialPageRoute(
                          //           builder: (context) =>
                          //               ForgotPasswordScreen(),
                          //         ),
                          //       );
                          //     },
                          //     child: Text(
                          //       "Forgot Password?",
                          //       style: TextStyle(
                          //         color: primaryColor,
                          //         fontSize: 14,
                          //       ),
                          //     ),
                          //   ),
                          // ),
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
                      onPressed: _handleSignIn,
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
                              "SIGN IN",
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
                            text: "Don't have an account? ",
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          TextSpan(
                            text: "Sign Up",
                            style: TextStyle(fontSize: 16, color: primaryColor),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SignupScreen(),
                                ),
                              ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20,),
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
