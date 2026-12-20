import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/reset_password_screen.dart';
import '../../features/authentication/presentation/signup_screen.dart';
import '../../features/authentication/presentation/splash_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/intro/presentation/gift_intro_screen.dart';
import '../../features/interactions/presentation/interaction_detail_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/pairing/presentation/pairing_screen.dart';
import '../../features/pairing/presentation/welcome_envelope_screen.dart';
import '../../features/profile/presentation/character_select_screen.dart';
import '../../features/profile/presentation/display_name_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/settings_screen.dart';
import '../../features/sweet_jar/presentation/sweet_jar_screen.dart';
import '../../features/widget_sync/presentation/widget_settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, _) => '/splash',
      ),
      GoRoute(
        path: '/splash',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: '/intro',
        builder: (_, state) => GiftIntroScreen(
          isReplay: state.uri.queryParameters['replay'] == '1',
        ),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/signup',
        builder: (_, _) => const SignupScreen(),
      ),
      GoRoute(
        path: '/auth/reset_password',
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/onboarding/display_name',
        builder: (_, _) => const DisplayNameScreen(),
      ),
      GoRoute(
        path: '/onboarding/character_select',
        builder: (_, _) => const CharacterSelectScreen(),
      ),
      GoRoute(
        path: '/pairing/create',
        builder: (_, _) => const PairingScreen(initialJoinTab: false),
      ),
      GoRoute(
        path: '/pairing/join',
        builder: (_, _) => const PairingScreen(initialJoinTab: true),
      ),
      GoRoute(
        path: '/home',
        builder: (_, _) => const HomeScreen(),
      ),
      GoRoute(
        path: '/welcome_envelope',
        builder: (_, state) => WelcomeEnvelopeScreen(
          isReplay: state.uri.queryParameters['replay'] == '1',
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/widget_settings',
        builder: (_, _) => const WidgetSettingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/sweet_jar',
        builder: (_, _) => const SweetJarScreen(),
      ),
      GoRoute(
        path: '/interaction_detail/:id',
        builder: (_, state) => InteractionDetailScreen(
          interactionId: state.pathParameters['id'] ?? '',
        ),
      ),
    ],
  );
});
