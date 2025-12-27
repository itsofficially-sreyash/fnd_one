import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class PostShareService {
  static const String customScheme = 'foundone'; // Your app's custom scheme
  static const String webFallback = 'https://found-one.vercel.app'; // Fallback website URL

  static void shareToWhatsApp({
    required String postId,
    required String postTitle,
    required String postContent,
  }) {
    // Create both custom scheme link and web fallback
    final String appLink = '$customScheme://post/$postId';
    final String webLink = '$webFallback/post/$postId';
    
    final String message = '''
🔍 $postTitle

$postContent

📱 Open in App: $webLink

👉 If the link doesn't open:
Download Found One (if not) → Go to App Info → Open by default → Add link → found-one.vercel.app → Add

That's it, you're good to go!

#FoundOne #LostAndFound
    ''';

    _launchWhatsApp(message);
  }

  static Future<void> _launchWhatsApp(String message) async {
    final String encodedMessage = Uri.encodeComponent(message);
    final Uri whatsappUrl = Uri.parse('https://wa.me/?text=$encodedMessage');
    
    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to regular share
        Share.share(message);
      }
    } catch (e) {
      print('Error launching WhatsApp: $e');
      Share.share(message);
    }
  }

  // Alternative: Generate shareable link that works with both app and web
  static void sharePost({
    required String postId,
    required String postTitle,
    required String postContent,
  }) {
    final String appLink = '$customScheme://post/$postId';
    final String webLink = '$webFallback/post/$postId';
    
    final String message = '''
🔍 *$postTitle*

$postContent

Open: $appLink
Web: $webLink

#FoundOne #LostAndFound
    ''';

    Share.share(message, subject: postTitle);
  }
}

// import 'package:share_plus/share_plus.dart';
// import 'package:url_launcher/url_launcher.dart';

// class PostShareService {
//   static Future<void> sharePost({
//     required String postId,
//     required String postTitle,
//     required String postContent,
//     String? imageUrl,
//   }) async {
//     // Create the deep link URL
//     final String deepLinkUrl = 'https://found-one.vercel.app/post/$postId';
    
//     // Create share text
//     final String shareText = '''
// $postTitle

// $postContent

// View full post: $deepLinkUrl
//     '''.trim();

//     try {
//       if (imageUrl != null) {
//         // Share with image
//         await Share.share(
//           shareText,
//           subject: postTitle,
//         );
//       } else {
//         // Share text only
//         await Share.share(
//           shareText,
//           subject: postTitle,
//         );
//       }
//     } catch (e) {
//       print('Error sharing post: $e');
//     }
//   }

//   // Alternative: Share directly to WhatsApp
//   static Future<void> shareToWhatsApp({
//     required String postId,
//     required String postTitle,
//     required String postContent,
//   }) async {
//     final String deepLinkUrl = 'https://found-one.vercel.app/post/$postId';
//     final String shareText = '''
// $postTitle

// $postContent

// View full post: $deepLinkUrl
//     '''.trim();

//     // WhatsApp URL scheme
//     final String whatsappUrl = 'https://wa.me/?text=${Uri.encodeComponent(shareText)}';
    
//     // You can use url_launcher package to open WhatsApp directly
//     await launchUrl(Uri.parse(whatsappUrl));
    
//     // Or use the general share that will show WhatsApp as an option
//     // await Share.share(shareText, subject: postTitle);
//   }
// }