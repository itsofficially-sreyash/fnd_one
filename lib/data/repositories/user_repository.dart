import 'package:FoundOne/data/Model/user_profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserRepository {
  final supabase = Supabase.instance.client;
  String _username = "";
  String _email = "";
  String _phoneNumber = "";
  int _numberOfPosts = 0;
  String? _imageUrl;

  String get username => _username;
  String get email => _email;
  String get phoneNumber => _phoneNumber;
  int get numberOfPosts => _numberOfPosts;
  String? get imageUrl => _imageUrl;

  Future<UserProfile?> fetchUserData() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        print("No user logged in");
        return null;
      }

      final response = await supabase
          .from("userProfile")
          .select()
          .eq("email", user.email!)
          .single();

      final userProfile = UserProfile.fromJson(response);

      _username = userProfile.userName;
      _email = userProfile.email;
      _phoneNumber = userProfile.phoneNumber!;
      _numberOfPosts = userProfile.numberOfPosts;
      _imageUrl = userProfile.imageUrl ?? "";

      return userProfile;
    } catch (e) {
      print("Error fetching user data: $e");
      return null;
    }
  }
}
