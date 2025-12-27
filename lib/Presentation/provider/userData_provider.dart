import 'package:FoundOne/data/Model/user_profile_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserdataProvider extends ChangeNotifier with WidgetsBindingObserver {
  late UserProfile _userProfile;
  final SupabaseClient supabaseClient = Supabase.instance.client;
  late String _username;
  String _phoneNumber = "";
  String _email = "";
  int _noOfPosts = 0;
  String _imageUrl = "";

  //getters
  UserProfile get userProfile => _userProfile;
  String get username => _username;
  String get phoneNumber => _phoneNumber;
  String get email => _email;
  int get noOfPostss => _noOfPosts;
  String get imageUrl => _imageUrl;

  UserdataProvider() {
    WidgetsBinding.instance.addObserver(this);
    //load user data when provider is created at app start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadUserData();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<UserProfile?> loadUserData() async {
    final userEmail = supabaseClient.auth.currentUser?.email;
    if (userEmail == null) return null;

    try {
      final noOfPosts = await supabaseClient
          .from("postDetails")
          .select()
          .eq("email", userEmail);

      await supabaseClient.from("userProfile").update({
        "numberOfPosts": noOfPosts.length,
      });

      final response = await supabaseClient
          .from("userProfile")
          .select()
          .eq("email", userEmail)
          .single();

      _userProfile = UserProfile.fromJson(response);

      _username = _userProfile.userName;
      _phoneNumber = _userProfile.phoneNumber != null
          ? _userProfile.phoneNumber.toString()
          : "";
      _email = _userProfile.email;
      _noOfPosts = _userProfile.numberOfPosts;
      _imageUrl = _userProfile.imageUrl != null
          ? _userProfile.imageUrl.toString()
          : "";

      notifyListeners();
    } catch (e) {
      print("Error loading user data: $e");
    }
  }

  Future<void> updateUserData(String username, String phoneNumber) async {
    try {
      final _user = supabaseClient.auth.currentUser;
      if (_user == null) return;

      await supabaseClient
          .from("userProfile")
          .update({"username": username, "phoneNumber": phoneNumber})
          .eq("email", _user!.email!);

      _username = username;
      _phoneNumber = phoneNumber;
      notifyListeners();
    } catch (e) {
      print("Error updating data: $e");
    }
  }
}

final userDataProvider = ChangeNotifierProvider<UserdataProvider>(
  (ref) => UserdataProvider(),
);
