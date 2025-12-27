import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class DeepLinkHandler {
  static final AppLinks _appLinks = AppLinks();
  static late Function(String) onLinkReceived;
  static StreamSubscription<Uri>? _linkSubscription;

  static void initialize(Function(String) callback) {
    onLinkReceived = callback;

    // Handle incoming links when app is already running
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) {
        print("Deep link received while app running: $uri");
        _handleIncomingLink(uri.toString());
      },
      onError: (err) {
        print("Deep link stream error: $err");
      },
    );

    // Handle initial link when app is launched from a link
    _handleInitialLink();
  }

  static Future<void> _handleInitialLink() async {
    try {
      final Uri? initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        print("Initial deep link received: $initialUri");
        _handleIncomingLink(initialUri.toString());
      }
    } catch (e) {
      print("Error getting initial link: $e");
    }
  }

  static void _handleIncomingLink(String link) {
    try {
      print("Processing deep link: $link");
      
      // Extract post ID from the link
      // Supports various URL formats:
      // https://yourapp.com/post/123
      // yourapp://post/123
      // foundone://post/123
      final uri = Uri.parse(link);
      
      print("URI path segments: ${uri.pathSegments}");
      
      if (uri.pathSegments.length >= 2 && uri.pathSegments[0] == 'post') {
        final postId = uri.pathSegments[1];
        print("Extracted post ID: $postId");
        
        if (postId.isNotEmpty) {
          onLinkReceived(postId);
        } else {
          print("Post ID is empty");
        }
      } else {
        print("Invalid deep link format: $link");
      }
    } catch (e) {
      print("Error handling deep link: $e");
    }
  }

  // Call this when the app is disposed
  static void dispose() {
    _linkSubscription?.cancel();
  }
}