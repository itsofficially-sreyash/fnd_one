import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FoundOne/Presentation/Screens/Home_Screen/home_screen.dart';
import 'package:FoundOne/Presentation/Screens/createPost/create_post_screen.dart';
import 'package:FoundOne/Presentation/Screens/feedback/feedback_screen.dart';
import 'package:FoundOne/Presentation/Screens/profile/profile_screen.dart';
import 'package:FoundOne/services/auth_service.dart';
import 'package:FoundOne/utils/constants.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentPage = 0;
  final List<Widget> _pages = [
    HomeScreen(),
    CreatePostScreen(),
    // EnhancedReverseImageSearchScreen(),
    ProfileScreen(isFromHome: false),
    ReviewScreen(),
  ];

  AuthService _authService = AuthService();
  bool _isConnectedToInternet = true;
  StreamSubscription? _internetStreamSubscription;
  InternetStatus? _previousStatus; // Track previous status to avoid duplicate notifications

  @override
  void initState() {
    super.initState();
    _initializeConnectivity();
  }

  Future<void> _initializeConnectivity() async {
    // Check initial connectivity status
    final bool isConnected = await InternetConnection().hasInternetAccess;
    setState(() {
      _isConnectedToInternet = isConnected;
    });

    // Start listening to connectivity changes
    _internetStreamSubscription = InternetConnection().onStatusChange.listen((
      InternetStatus status,
    ) {
      // Only process if status actually changed
      if (_previousStatus != status) {
        _previousStatus = status;
        _handleConnectivityChange(status);
      }
    });
  }

  void _handleConnectivityChange(InternetStatus status) {
    switch (status) {
      case InternetStatus.connected:
        if (!_isConnectedToInternet) {
          // Only show snackbar if we were previously offline
          setState(() {
            _isConnectedToInternet = true;
          });
          _showConnectivitySnackbar(isOnline: true);
        }
        break;
      case InternetStatus.disconnected:
        if (_isConnectedToInternet) {
          // Only show snackbar if we were previously online
          setState(() {
            _isConnectedToInternet = false;
          });
          _showConnectivitySnackbar(isOnline: false);
        }
        break;
      default:
        // Handle unknown status as connected
        if (!_isConnectedToInternet) {
          setState(() {
            _isConnectedToInternet = true;
          });
        }
        break;
    }
  }

  void _showConnectivitySnackbar({required bool isOnline}) {
    // Clear any existing snackbars
    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isOnline 
            ? const Color.fromARGB(255, 53, 127, 57)
            : Colors.red.shade400,
        duration: Duration(seconds: isOnline ? 2 : 4), // Shorter duration for online notification
        content: Row(
          children: [
            Icon(
              isOnline ? Icons.wifi : Icons.wifi_off, 
              color: Colors.white, 
              size: 20
            ),
            SizedBox(width: 8),
            Text(
              isOnline ? "Back online!" : "No internet connection!",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            Spacer(),
            GestureDetector(
              onTap: () => ScaffoldMessenger.of(context).clearSnackBars(),
              child: Icon(
                CupertinoIcons.clear, 
                size: 20, 
                color: Colors.white,
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _internetStreamSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentPage],
      bottomNavigationBar: Container(
        height: 55,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
        ),
        child: Column(
          children: [
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItems(CupertinoIcons.home, "A", 0),
                _buildNavItems(
                  CupertinoIcons.pencil_ellipsis_rectangle,
                  "B",
                  1,
                ),
                // _buildNavItems(CupertinoIcons.search, "C", 2),
                _buildNavItems(CupertinoIcons.person_crop_square, "D", 2),
                _buildNavItems(CupertinoIcons.exclamationmark_bubble, "E", 3),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItems(IconData icon, String label, int index) {
    return InkWell(
      onTap: () {
        setState(() {
          _currentPage = index;
        });
        
        // Only show offline notification when navigating if actually offline
        if (!_isConnectedToInternet) {
          _showConnectivitySnackbar(isOnline: false);
        }
      },
      child: Column(
        children: [
          Icon(
            icon,
            size: 30,
            weight: 100,
            color: _currentPage == index ? primaryColor : Colors.grey,
          ),
          SizedBox(height: 3),
          CircleAvatar(
            radius: 3,
            backgroundColor: _currentPage == index
                ? primaryColor
                : Colors.transparent,
          ),
        ],
      ),
    );
  }
}