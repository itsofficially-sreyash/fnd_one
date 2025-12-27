import 'package:FoundOne/Presentation/provider/post_provider.dart';
import 'package:FoundOne/Presentation/widgets/custom_text_form_field.dart';
import 'package:FoundOne/Presentation/widgets/posts_display.dart';
import 'package:FoundOne/data/Model/post_model.dart';
import 'package:FoundOne/data/repositories/user_repository.dart';
import 'package:FoundOne/services/auth_service.dart';
import 'package:FoundOne/utils/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyPostsScreen extends ConsumerStatefulWidget {
  const MyPostsScreen({super.key});

  @override
  ConsumerState<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends ConsumerState<MyPostsScreen> {
  final _formKey = GlobalKey<FormState>();
  final supabase = Supabase.instance.client;
  AuthService _authService = AuthService();
  UserRepository userRepository = UserRepository();
  TextEditingController _searchController = TextEditingController();
  TextEditingController _receiversName = TextEditingController();
  TextEditingController _receiversPhoneNumber = TextEditingController();
  List<PostModel> _allPosts = [];

  // Pagination related variables
  final ScrollController _scrollController = ScrollController();
  List<PostModel> _filteredPosts = [];
  bool _isLoadingMore = false;
  bool _hasMorePosts = true;
  String _searchQuery = "";
  String? name;
  bool _isLoading = false;
  User? user;
  bool _isShrinked = false;

  @override
  void initState() {
    super.initState();
    fetchUserName();
    userRepository.fetchUserData();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialPosts();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _receiversName.dispose();
    _receiversPhoneNumber.dispose();
    super.dispose();
  }

  // Scroll listener for pagination
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load when 200px from bottom
      if (_searchQuery.isEmpty &&
          ref.read(postProvider).hasMorePosts &&
          !ref.read(postProvider).isLoadingMore) {
        _loadMorePosts();
      }
    }
  }

  // Load initial posts
  void _loadInitialPosts() {
    _runFilter(_searchController.text.trim());
  }

  // Load more posts for pagination
  Future<void> _loadMorePosts() async {
    if (_searchQuery.isNotEmpty) return; // Don't paginate when searching

    try {
      // Use the provider's loadMorePosts method
      await ref.read(postProvider).loadMorePosts();

      // Update filtered posts
      final allPosts = ref.read(postProvider).posts;
      final providerHasMore = ref.read(postProvider).hasMorePosts;

      setState(() {
        _filteredPosts = allPosts;
        _hasMorePosts = providerHasMore;
        _isLoadingMore = ref.read(postProvider).isLoadingMore;
      });
    } catch (e) {
      print("Error loading more posts: $e");
    }
  }

  Future<void> fetchUserName() async {
    try {
      user = supabase.auth.currentUser;
      if (user == null) {
        print("User not found");
        return;
      }

      final userEmail = user!.email;
      if (userEmail == null) {
        print("User email is null");
        return;
      }

      final response = await supabase
          .from("userProfile")
          .select("username")
          .eq("email", userEmail)
          .single();

      if (response != null && response['username'] != null) {
        setState(() {
          this.name = response['username'] as String;
        });
      } else {
        print("Username not found in database");
        setState(() {
          this.name = "User";
        });
      }
    } catch (e) {
      print("Error fetching name: $e");
      setState(() {
        this.name = "User";
      });
    }
  }

  Future<void> _updateItemStatus(
    String postId,
    String name,
    String phoneNumber,
  ) async {
    if (_formKey.currentState!.validate()) {
      try {
        await supabase
            .from("postDetails")
            .update({"handedTo": name, "phoneNumber": phoneNumber})
            .eq('id', postId); // Add WHERE clause to update specific post

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Post status updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );

          // Refresh posts to show updated data
          await ref.read(postProvider).refreshPosts();
          _runFilter(_searchController.text.trim());
        }
      } catch (e) {
        print("Error while updating post status: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update post status'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _runFilter(String keyword) {
    setState(() {
      _searchQuery = keyword;
      _allPosts = ref.read(postProvider).allPosts;
      _filteredPosts = _allPosts;
      // if (keyword.isEmpty) {
      // } else {
      //   _filteredPosts = _allPosts
      //       .where(
      //         (post) =>
      //             post.title.toLowerCase().contains(keyword.toLowerCase()) ||
      //             post.description.toLowerCase().contains(
      //               keyword.toLowerCase(),
      //             ) ||
      //             post.category.toLowerCase().contains(keyword.toLowerCase()),
      //       )
      //       .toList();
      // }
    });
  }

  void changeAspectRatio() {
    setState(() {
      _isShrinked = !_isShrinked;
    });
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

  @override
  Widget build(BuildContext context) {
    final post = ref.watch(postProvider);
    Size size = MediaQuery.of(context).size;

    if (_filteredPosts.isEmpty &&
        post.posts.isNotEmpty &&
        _searchQuery.isEmpty) {
      _filteredPosts = post.posts;
    }

    return Scaffold(
      appBar: AppBar(
        // backgroundColor: primaryColor.withOpacity(0.4),
        forceMaterialTransparency: true,
      ),
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              // color: primaryColor.withOpacity(0.4),
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => _runFilter(value),
                      decoration: InputDecoration(
                        hintText: "Search titles, description, category...",
                        hintStyle: TextStyle(fontSize: 13),
                        prefixIcon: Icon(
                          CupertinoIcons.search,
                          color: Colors.black,
                        ),
                        filled: true,
                        fillColor: primaryColor.withOpacity(0.2),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            _filteredPosts.isEmpty
                ? Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CupertinoIcons.exclamationmark_circle,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16),
                          Text(
                            "No Posts uploaded!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Expanded(
                    flex: 1,
                    child: ListView.builder(
                      controller: _scrollController,
                      shrinkWrap: true,
                      physics: BouncingScrollPhysics(),
                      itemCount:
                          _filteredPosts.length +
                          (ref.watch(postProvider).isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        // Show loading indicator at the bottom when loading more
                        if (index == _filteredPosts.length) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Center(
                              child: LoadingAnimationWidget.inkDrop(
                                color: primaryColor,
                                size: 30,
                              ),
                            ),
                          );
                        }

                        final singlePost = _allPosts[index];
                        if (singlePost.email == user!.email) {
                          return Stack(
                            children: [
                              PostsDisplay(
                                singlePost,
                                user!.email!,
                                _isShrinked,
                                () => receiversDetails(
                                  context,
                                  singlePost.id.toString(),
                                ),
                              ),
                              singlePost.imageUrl != ""
                                  ? Positioned(
                                      top: 10,
                                      right: 20,
                                      child: GestureDetector(
                                        onTap: changeAspectRatio,
                                        child: Container(
                                          width: 45,
                                          height: 45,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                            color: Colors.white,
                                          ),
                                          child: _isShrinked == false
                                              ? Icon(
                                                  CupertinoIcons
                                                      .arrow_down_right_arrow_up_left,
                                                  color: Colors.black,
                                                  size: 20,
                                                )
                                              : Icon(
                                                  CupertinoIcons
                                                      .arrow_up_left_arrow_down_right,
                                                  color: Colors.black,
                                                  size: 20,
                                                ),
                                        ),
                                      ),
                                    )
                                  : SizedBox(),
                            ],
                          );
                        } else {
                          return SizedBox();
                        }
                      },
                    ),
                  ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          setState(() {
            _isLoading = true;
          });

          // Reset and reload posts using provider's refresh method
          await ref.read(postProvider).refreshPosts();
          _runFilter(_searchController.text.trim());
          fetchUserName();

          setState(() {
            _isLoading = false;
          });
        },
        tooltip: 'Reload Posts',
        backgroundColor: primaryColor,
        child: _isLoading
            ? LoadingAnimationWidget.inkDrop(color: Colors.white, size: 20)
            : Icon(CupertinoIcons.arrow_clockwise, color: Colors.white),
      ),
    );
  }

  Future<dynamic> receiversDetails(BuildContext context, String postId) {
    // Clear previous values
    _receiversName.clear();
    _receiversPhoneNumber.clear();

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Enter Receiver's Details",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  "Enter the following details of the person to whom you handed the item.",
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                CustomTextFormField(
                  controller: _receiversName,
                  hintText: "Receiver's Name",
                ),
                SizedBox(height: 15),
                CustomTextFormField(
                  controller: _receiversPhoneNumber,
                  hintText: "Receiver's Phone Number",
                  keyboardType: TextInputType.phone,
                  validator: _validatePhoneNumber,
                ),
                SizedBox(height: 25),
                ElevatedButton(
                  onPressed: () async {
                    if (_receiversName.text.trim().isEmpty ||
                        _receiversPhoneNumber.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please fill all fields'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    Navigator.pop(context); // Close the bottom sheet
                    await _updateItemStatus(
                      postId,
                      _receiversName.text.trim(),
                      _receiversPhoneNumber.text.trim(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    elevation: 0,
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: Text(
                    "Update Status",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
