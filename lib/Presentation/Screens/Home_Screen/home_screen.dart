
import 'package:FoundOne/Presentation/Screens/profile/profile_screen.dart';
import 'package:FoundOne/services/smart_search_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:FoundOne/Presentation/widgets/custom_text_form_field.dart';
import 'package:FoundOne/Presentation/widgets/posts_display.dart';
import 'package:FoundOne/Presentation/provider/post_provider.dart';
import 'package:FoundOne/data/Model/post_model.dart';
import 'package:FoundOne/services/auth_service.dart';
import 'package:FoundOne/utils/constants.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final supabase = Supabase.instance.client;
  AuthService _authService = AuthService();
  final List<String> _categories = ["All", "Lost", "Found"];
  TextEditingController _searchController = TextEditingController();
  TextEditingController _receiversName = TextEditingController();
  TextEditingController _receiversPhoneNumber = TextEditingController();
  String pfpUrl = "";

  // Pagination related variables
  final ScrollController _scrollController = ScrollController();
  List<PostModel> _filteredPosts = [];
  bool _isLoadingMore = false;
  bool _hasMorePosts = true;
  String _searchQuery = "";
  String? selectedCategory = "All"; // Default to "All"
  String? name;
  bool _isLoading = false;
  User? user;
  bool _isShrinked = false;
  List<String> _searchSuggestions = [];
  bool _showSuggestions = false;
  final FocusNode _searchFocusNode = FocusNode();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    fetchUserName();
    ref.read(postProvider).refreshPosts();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialPosts();
    });

    _searchFocusNode.addListener(() {
      setState(() {
        _showSuggestions =
            _searchFocusNode.hasFocus && _searchSuggestions.isNotEmpty;
      });
    });
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _receiversName.dispose();
    _receiversPhoneNumber.dispose();
    super.dispose();
  }

  // Scroll listener for pagination - UPDATED TO SUPPORT ALL CATEGORIES
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load when 200px from bottom
      if (_searchQuery.isEmpty && // Only paginate when not searching
          ref.read(postProvider).hasMorePosts &&
          !ref.read(postProvider).isLoadingMore) {
        _loadMorePosts();
      }
    }
  }

  // Load initial posts
  void _loadInitialPosts() {
    _applyFilters();
  }

  // Load more posts for pagination - UPDATED TO SUPPORT CATEGORIES
  Future<void> _loadMorePosts() async {
    // Don't paginate when searching
    if (_searchQuery.isNotEmpty) return;

    try {
      // Use the provider's loadMorePosts method
      await ref.read(postProvider).loadMorePosts();

      // Update filtered posts by reapplying current filters
      _applyFilters();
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
          .select("username, imageUrl")
          .eq("email", userEmail)
          .single();

      if (response != null && response['username'] != null) {
        setState(() {
          this.name = response['username'] as String;
          print(this.name);
          this.pfpUrl = response['imageUrl'] != null
              ? response['imageUrl'] as String
              : "";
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
        _applyFilters();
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

  void _runSmartFilter(String keyword) {
    setState(() {
      _searchQuery = keyword.trim(); // Trim whitespace
      final allPosts = ref.read(postProvider).allPosts;

      print("Search Query: '$_searchQuery'"); // Debug print
      print("Total posts: ${allPosts.length}"); // Debug print

      if (_searchQuery.isEmpty) {
        // Reset to show all posts or category filtered posts
        if (selectedCategory == "All") {
          _filteredPosts = List.from(allPosts); // Create a copy
        } else {
          _filteredPosts = allPosts
              .where(
                (post) =>
                    post.category.toLowerCase() ==
                    selectedCategory!.toLowerCase(),
              )
              .toList();
        }
        _searchSuggestions = [];
        _showSuggestions = false;
      } else {
        // Get search suggestions first
        _searchSuggestions = SmartSearchService.getSearchSuggestions(
          _searchQuery,
          allPosts,
        );
        _showSuggestions =
            _searchFocusNode.hasFocus && _searchSuggestions.isNotEmpty;

        // Apply smart search - make sure SmartSearchService.fuzzySearch returns results
        List<PostModel> smartSearchResults = SmartSearchService.fuzzySearch(
          allPosts,
          _searchQuery,
        );

        print(
          "Smart search results: ${smartSearchResults.length}",
        ); // Debug print

        // If SmartSearchService doesn't return results, fallback to basic search
        if (smartSearchResults.isEmpty && _searchQuery.isNotEmpty) {
          smartSearchResults = allPosts
              .where(
                (post) =>
                    post.title.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ) ||
                    post.description.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ) ||
                    post.category.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ),
              )
              .toList();
          print(
            "Fallback search results: ${smartSearchResults.length}",
          ); // Debug print
        }

        // Apply category filter if selected and not "All"
        if (selectedCategory != null && selectedCategory != "All") {
          smartSearchResults = smartSearchResults
              .where(
                (post) =>
                    post.category.toLowerCase() ==
                    selectedCategory!.toLowerCase(),
              )
              .toList();
        }

        _filteredPosts = smartSearchResults;
        print("Final filtered posts: ${_filteredPosts.length}"); // Debug print
      }
    });
  }

  // UPDATED _applyFilters method to work with pagination
  void _applyFilters() {
    setState(() {
      final allPosts = ref
          .read(postProvider)
          .posts; // Use posts (paginated) instead of allPosts
      List<PostModel> filteredPosts = List.from(allPosts); // Create a copy

      print(
        "Applying filters - Category: $selectedCategory, Search: '$_searchQuery'",
      ); // Debug

      // Apply category filter first
      if (selectedCategory != null && selectedCategory != "All") {
        filteredPosts = filteredPosts
            .where(
              (post) =>
                  post.category.toLowerCase() ==
                  selectedCategory!.toLowerCase(),
            )
            .toList();
      }

      // Apply search filter
      if (_searchQuery.isNotEmpty) {
        // Try smart search first
        List<PostModel> smartResults = SmartSearchService.fuzzySearch(
          filteredPosts,
          _searchQuery,
        );

        // Fallback to basic search if smart search returns no results
        if (smartResults.isEmpty) {
          smartResults = filteredPosts
              .where(
                (post) =>
                    post.title.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ) ||
                    post.description.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ) ||
                    post.category.toLowerCase().contains(
                      _searchQuery.toLowerCase(),
                    ),
              )
              .toList();
        }

        filteredPosts = smartResults;
      }

      _filteredPosts = filteredPosts;
      print("Final filtered posts count: ${_filteredPosts.length}"); // Debug
    });
  }

  void _selectSuggestion(String suggestion) {
    _searchController.text = suggestion;
    _runSmartFilter(suggestion);
    _searchFocusNode.unfocus();
  }

  void _onCategoryTap(String category) {
    setState(() {
      selectedCategory = category;
    });
    _applyFilters();
  }

  void changeAspectRatio() {
    setState(() {
      _isShrinked = !_isShrinked;
    });
  }

  // Method to get filtered posts count for display
  String _getFilterStatusText() {
    final totalPosts = ref.read(postProvider).posts.length;
    final filteredCount = _filteredPosts.length;

    if (_searchQuery.isNotEmpty && selectedCategory != "All") {
      return "Found $filteredCount posts for \"$_searchQuery\" in $selectedCategory";
    } else if (_searchQuery.isNotEmpty) {
      return "Found $filteredCount posts for \"$_searchQuery\"";
    } else if (selectedCategory != "All") {
      return "Showing $filteredCount $selectedCategory posts";
    } else {
      return "Showing all $totalPosts posts";
    }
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
    final post = ref.watch(postProvider);
    Size size = MediaQuery.of(context).size;

    // Initialize filtered posts if empty and we have posts
    if (_filteredPosts.isEmpty &&
        post.posts.isNotEmpty &&
        _searchQuery.isEmpty &&
        selectedCategory == "All") {
      _filteredPosts = post.posts;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            Material(
              elevation: 1,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: Container(
                width: size.width,
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 5),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ProfileScreen(isFromHome: true),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: pfpUrl == ""
                                        ? Colors.white
                                        : Colors.transparent,
                                    backgroundImage: pfpUrl != ""
                                        ? NetworkImage(pfpUrl)
                                        : null,
                                    radius: 25,
                                    child: pfpUrl == ""
                                        ? Text(
                                            name != null && name!.isNotEmpty
                                                ? name![0]
                                                : "U",
                                            style: TextStyle(
                                              color: primaryColor,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          )
                                        : SizedBox(),
                                  ),
                                  SizedBox(width: 10),
                                  // Use Flexible instead of fixed width
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Welcome Back",
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w400,
                                            fontSize: 17,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          "${name ?? "User"}",
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 23,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Spacer(), // This will push the help button to the right
                            GestureDetector(
                              onTap: () =>
                                  sendEmail("foundone.pvt.ltd@gmail.com"),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: primaryColor),
                                  color: Colors.white.withOpacity(0.9),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      CupertinoIcons.question_circle,
                                      color: primaryColor,
                                      size: 18,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      "Help",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 18),
                        TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          onChanged: (value) => _runSmartFilter(value),
                          decoration: InputDecoration(
                            hintText:
                                "Smart search: bottle, milton, phone, etc...",
                            hintStyle: TextStyle(fontSize: 13),
                            prefixIcon: Icon(
                              CupertinoIcons.search,
                              color: primaryColor,
                            ),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_searchQuery.isNotEmpty)
                                  IconButton(
                                    icon: Icon(
                                      CupertinoIcons.clear,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      _runSmartFilter("");
                                    },
                                  ),
                                IconButton(
                                  icon: Icon(
                                    CupertinoIcons.lightbulb,
                                    color: Colors.orange,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    // Show smart search help
                                    _showSmartSearchHelp(context);
                                  },
                                ),
                              ],
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        // Search suggestions
                        if (_showSuggestions)
                          Container(
                            margin: EdgeInsets.only(top: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text(
                                    "Smart Suggestions:",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                ..._searchSuggestions
                                    .map(
                                      (suggestion) => ListTile(
                                        dense: true,
                                        leading: Icon(
                                          CupertinoIcons.arrow_turn_down_right,
                                          size: 16,
                                          color: primaryColor,
                                        ),
                                        title: Text(
                                          suggestion,
                                          style: TextStyle(fontSize: 14),
                                        ),
                                        onTap: () =>
                                            _selectSuggestion(suggestion),
                                      ),
                                    )
                                    .toList(),
                              ],
                            ),
                          ),
                        SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            categoryList(),
            // Filter status indicator
            if (_searchQuery.isNotEmpty || selectedCategory != "All")
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                color: Colors.grey[100],
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.info_circle,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _getFilterStatusText(),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty || selectedCategory != "All")
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          _onCategoryTap("All");
                          _runSmartFilter("");
                        },
                        child: Text(
                          "Clear",
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            _filteredPosts.isEmpty
                ? Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _searchQuery.isNotEmpty || selectedCategory != "All"
                                ? Icons.search_off
                                : Icons.hourglass_empty,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16),
                          Text(
                            _searchQuery.isNotEmpty || selectedCategory != "All"
                                ? "No posts found for your search criteria.\nTry adjusting your filters."
                                : "Posts coming soon...\nBy the way,\nHave you checked your internet connection?",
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
                          (ref.watch(postProvider).isLoadingMore &&
                                  _searchQuery
                                      .isEmpty // Show loading for all categories when not searching
                              ? 1
                              : 0),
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

                        final singlePost = _filteredPosts[index];
                        return Stack(
                          children: [
                            PostsDisplay(
                              singlePost,
                              user?.email ?? "",
                              _isShrinked,
                              () => receiversDetails(
                                context,
                                singlePost.id.toString(),
                              ),
                            ),
                            singlePost.imageUrl != ""
                                ? Positioned(
                                    top: 12,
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
          _applyFilters(); // Use the new combined filter method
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

  SizedBox categoryList() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: BouncingScrollPhysics(),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = selectedCategory == category;

          return Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 15 : 0,
              right: 15,
              top: 8,
              bottom: 8,
            ),
            child: GestureDetector(
              onTap: () => _onCategoryTap(category),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    width: 1,
                    color: isSelected ? primaryColor : Colors.grey,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    category == "All"
                        ? Icon(
                            CupertinoIcons.rectangle_grid_2x2,
                            size: 15,
                            color: isSelected ? Colors.white : Colors.grey,
                          )
                        : category == "Lost"
                        ? Icon(
                            CupertinoIcons.exclamationmark_circle,
                            size: 15,
                            color: isSelected ? Colors.white : Colors.grey,
                          )
                        : Icon(
                            CupertinoIcons.check_mark_circled,
                            size: 15,
                            color: isSelected ? Colors.white : Colors.grey,
                          ),
                    SizedBox(width: 4),
                    Text(
                      category,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSmartSearchHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(CupertinoIcons.lightbulb, color: Colors.orange),
            SizedBox(width: 8),
            Text("Smart Search Tips"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("🔍 Search smarter with these examples:\n"),
            _buildHelpItem(
              "bottle",
              "Finds: milton, flask, container, tumbler",
            ),
            _buildHelpItem(
              "phone",
              "Finds: mobile, smartphone, iPhone, Samsung",
            ),
            _buildHelpItem("bag", "Finds: backpack, purse, handbag, satchel"),
            _buildHelpItem("milton", "Finds: bottle, flask, water bottle"),
            Text(
              "\n💡 The app understands brands, synonyms, and similar words!",
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Got it!"),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(String search, String finds) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: TextStyle(color: Colors.black, fontSize: 14),
          children: [
            TextSpan(
              text: "\"$search\" → ",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            TextSpan(text: finds),
          ],
        ),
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
                    if (_formKey.currentState!.validate()) {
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
                    }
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
