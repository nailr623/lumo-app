import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../features/home/home_screen.dart';
import '../../features/chat/presentation/chat_list_screen.dart';
import '../../features/chat/presentation/chat_room_screen.dart';
import '../../features/ai/presentation/ai_studio_screen.dart';
import '../../features/video_chat/video_chat_screen.dart';
import '../../features/video_chat/random_video_chat_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/general_settings_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/settings/presentation/smart_controls_screen.dart';
import '../../features/settings/presentation/help_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/ai/presentation/model_download_screen.dart';
import '../../features/legal/privacy_screen.dart';
import '../../features/legal/terms_screen.dart';
import '../../features/settings/presentation/about_screen.dart';
import '../providers/auth_provider.dart';
import '../providers/local_ai_provider.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter router(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final localAIProvider = Provider.of<LocalAIProvider>(
      context,
      listen: false,
    );

    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/',
      refreshListenable: authProvider,
      debugLogDiagnostics: true,
      redirect: (context, state) async {
        final isAuthRoute =
            state.matchedLocation == '/login' ||
            state.matchedLocation == '/register' ||
            state.matchedLocation == '/forgot-password';
        final loggedIn = authProvider.isAuthenticated;

        // 1. Auth Guard (Strictly keeps logged in users out of Login page)
        if (loggedIn && isAuthRoute) return '/';

        // 2. AI Model Guard
        // If user tries to access AI features without a loaded model, force download screen.
        final isAIRoute =
            state.matchedLocation.startsWith('/chat') ||
            state.matchedLocation.startsWith('/studio');

        if (isAIRoute && !localAIProvider.isModelLoaded) {
          // We need to check if the file physically exists,
          // but LocalAIService.isReady only tells us if it's LOADED into RAM.
          // However, for the UX flow, if it's not ready, we divert to download.
          // The Download Screen will handle the "check if file exists" logic internally
          // and skip if it's already there (fast verify).
          return '/download-model?next=${state.matchedLocation}';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/download-model',
          name: 'download-model',
          builder: (context, state) {
            final next = state.uri.queryParameters['next'] ?? '/';
            return ModelDownloadScreen(nextRoute: next);
          },
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/forgot-password',
          name: 'forgot-password',
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: '/',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/chat',
          name: 'chat',
          builder: (context, state) => const ChatListScreen(),
          routes: [
            GoRoute(
              path: 'room/:userName',
              name: 'chat-room',
              builder: (context, state) {
                final userName = state.pathParameters['userName'] ?? 'User';
                return ChatRoomScreen(userName: userName);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/studio',
          name: 'studio',
          builder: (context, state) => const AIStudioScreen(),
        ),
        GoRoute(
          path: '/video',
          name: 'video',
          builder: (context, state) => const VideoChatScreen(),
        ),
        GoRoute(
          path: '/random-video',
          name: 'random-video',
          builder: (context, state) => const RandomVideoChatScreen(),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          builder: (context, state) => const ProfileScreen(),
          routes: [
            GoRoute(
              path: 'edit',
              name: 'edit-profile',
              builder: (context, state) => const EditProfileScreen(),
            ),
            GoRoute(
              path: 'settings/:category',
              name: 'settings',
              builder: (context, state) {
                final category = state.pathParameters['category'] ?? 'General';
                return GeneralSettingsScreen(category: category);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/controls',
          name: 'controls',
          builder: (context, state) => const SmartControlsScreen(),
        ),
        GoRoute(
          path: '/help',
          name: 'help',
          builder: (context, state) => const HelpScreen(),
        ),
        GoRoute(
          path: '/privacy',
          name: 'privacy',
          builder: (context, state) => const PrivacyPolicyScreen(),
        ),
        GoRoute(
          path: '/terms',
          name: 'terms',
          builder: (context, state) => const TermsOfServiceScreen(),
        ),
        GoRoute(
          path: '/about',
          name: 'about',
          builder: (context, state) => const AboutScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text('ROUTE_NOT_FOUND: ${state.error}')),
      ),
    );
  }
}
