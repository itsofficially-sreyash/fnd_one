import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; 
import 'package:FoundOne/Presentation/Screens/auth/login_screen.dart';
import 'package:FoundOne/Presentation/Screens/onboarding/onboarding_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  //sign up
  Future<String?> signUp(
    String email,
    String password,
    String userName,
    String? phoneNumber,
    int? numberOfPosts,
  ) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );
      if (response.user != null) {
        await supabase.from("userProfile").insert({
          "username": userName,
          "email": email,
          "phoneNumber": phoneNumber,
          "numberOfPosts": numberOfPosts,
          "password": password,
        });
        return null;
      }
      return "An unknown error occurred";
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return "Error: $e";
    }
  }

  //sign in
  Future<String?> signIn(String email, String password) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        password: password,
        email: email,
      );
      if (response.user != null) return null;
      return "Invalid email or password";
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return "Error: $e";
    }
  }

  Future<String?> sendResetPasswordEmail(String email) async {
    try {
      await supabase.auth.resetPasswordForEmail(
        email,
        redirectTo:
            "https://preview-email-verification-page-kzmr0m4shlsruspj7627.vusercontent.net/",
      );
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return "Error: $e";
    }
  }

  Future<String?> updatePassword(String newPassword, String uid) async {
    try {
      print("Attempting to update password for uid: $uid");
      print("New password length: ${newPassword.length}");

      // Method 1: Try using admin API (requires service role key)
      final response = await supabase.auth.admin.updateUserById(
        uid,
        attributes: AdminUserAttributes(password: newPassword),
      );

      print("Admin update response: ${response.user?.id}");

      if (response.user != null) {
        return null; // success
      }
      return "Failed to update password - no user returned";
    } on AuthException catch (e) {
      print("AuthException: ${e.message}");
      print("AuthException code: ${e.statusCode}");
      return "Authentication error: ${e.message}";
    } on PostgrestException catch (e) {
      print("PostgrestException: ${e.message}");
      print("PostgrestException code: ${e.code}");
      return "Database error: ${e.message}";
    } catch (e) {
      print("General error: $e");
      print("Error type: ${e.runtimeType}");
      return "Unexpected error: $e";
    }
  }

  //   //sign out - Fixed to use GoRouter
  //   Future<void> signOut(BuildContext context) async {
  //     try {
  //       await supabase.auth.signOut();
  //       if (!context.mounted) return;

  //       // Navigate to root path, let AuthCheck handle the routing
  //       // This works with your existing auth state management
  //       context.go('/');

  //     } catch (e) {
  //       print(e.toString());
  //     }
  //   }

  //sign out - Alternative approach with forced navigation
  Future<void> signOut(BuildContext context) async {
    try {
      print("step1");
      await supabase.auth.signOut();
      print("step2");
      // Navigator.pushReplacement(
      //   context,
      //   MaterialPageRoute(builder: (context) => OnboardingScreen()),
      // );
      // print("step3");
      if (!context.mounted) return;

      // Force clear any cached auth state
      // await Future.delayed(Duration(milliseconds: 100));

      // Navigate directly to onboarding, bypassing redirect logic
      // context.go('/onboarding');

      // Alternative: If you want to ensure complete navigation reset
      // You can also try:
      if (context.mounted) {
        // context.goNamed('/onboarding'); // if using named routes
        print("step4");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => OnboardingScreen()),
        );
      }
      print("step5");
    } catch (e) {
      print('Sign out error: $e');
      // Fallback: try navigating anyway
      if (context.mounted) {
        context.go('/onboarding');
      }
    }
  }
}
