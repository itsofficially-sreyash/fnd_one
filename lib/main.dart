
import 'package:FoundOne/Presentation/Screens/itemDetails/item_specific_screen.dart';
import 'package:email_otp/email_otp.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:FoundOne/Presentation/Screens/Home_Screen/main_screen.dart';
import 'package:FoundOne/Presentation/Screens/onboarding/onboarding_screen.dart';
import 'package:FoundOne/services/app_links_deep_link.dart';
import 'package:FoundOne/utils/constants.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
    overlays: [SystemUiOverlay.top],
  );
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await dotenv.load(fileName: ".env");
  final supabaseUrl = dotenv.env["SUPABASE_URL"]!;
  final supabaseKey = dotenv.env["SUPABASE_KEY"]!;
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);

  EmailOTP.config(
    appName: 'Found One',
    otpType: OTPType.numeric,
    expiry: 30000,
    emailTheme: EmailTheme.v4,
    appEmail: 'foundone.pvt.ltd@gmail.com',
    otpLength: 6,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter router;

  @override
  void initState() {
    super.initState();

    // Initialize router
    router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: "/", builder: (_, __) => AuthCheck()),
        GoRoute(path: "/main", builder: (_, __) => MainScreen()),
        GoRoute(path: "/onboarding", builder: (_, __) => OnboardingScreen()),
        GoRoute(
          path: "/post/:postId",
          builder: (context, state) {
            final postId = state.pathParameters["postId"]!;
            return ItemSpecificScreen(postId: postId, isHomePage: true,);
          },
        ),
      ],
      // Improved redirect logic
      redirect: (context, state) {
        final supabase = Supabase.instance.client;
        final session = supabase.auth.currentSession;

        // If user is going to a specific post, allow access regardless of auth status
        if (state.fullPath?.startsWith('/post/') == true) {
          return null; // Allow access to post
        }

        // If user is on root path, let AuthCheck handle the routing
        if (state.fullPath == '/') {
          return null;
        }

        // For other routes, check authentication
        if (session == null && state.fullPath != '/onboarding') {
          return '/onboarding';
        } else if (session != null && state.fullPath == '/onboarding') {
          return '/main';
        }

        return null; // No redirect needed
      },
    );

    // Initialize deep links after router is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkHandler.initialize((String postId) {
        router.go('/post/$postId');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: MaterialApp.router(
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          title: 'FOUND ONE',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
          ),
        ),
      ),
    );
  }
}

class AuthCheck extends StatelessWidget {
  final supabase = Supabase.instance.client;
  AuthCheck({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = supabase.auth.currentSession;
        
        // Add a small delay to ensure auth state is properly updated
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: primaryColor),
            ),
          );
        }
        
        if (session != null) {
          return MainScreen();
        } else {
          return OnboardingScreen();
        }
      },
    );
  }
}

