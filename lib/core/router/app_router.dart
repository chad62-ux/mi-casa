import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/otp_args.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/profile_choice_screen.dart';
import '../../features/auth/presentation/profile_setup_screen.dart';
import '../../features/auth/presentation/signup_phone_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../models/user_profile.dart';

/// Chemins de navigation de l'application.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const login = '/login';
  static const signup = '/signup';
  static const otp = '/otp';
  static const profileSetup = '/profile-setup';
  static const home = '/home';
  static const profileChoice = '/profile';
}

/// Routeur central (go_router).
///
/// [create] renvoie une instance neuve : chaque lancement de l'application
/// (et chaque test) démarre avec un historique propre.
abstract final class AppRouter {
  static GoRouter create() {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: AppRoutes.welcome,
          builder: (context, state) => const WelcomeScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.signup,
          builder: (context, state) => SignupPhoneScreen(
            role: state.extra is String ? state.extra as String : null,
          ),
        ),
        GoRoute(
          path: AppRoutes.otp,
          builder: (context, state) {
            final args = state.extra;
            return OtpScreen(
              phoneNumber: args is OtpArgs
                  ? args.phoneNumber
                  : OtpScreen.defaultPhone,
              isSignup: args is OtpArgs ? args.isSignup : true,
              role: args is OtpArgs ? args.role : null,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.profileSetup,
          builder: (context, state) {
            final extra = state.extra;
            return ProfileSetupScreen(
              phoneNumber: extra is Map
                  ? extra['phone'] as String?
                  : (extra is String ? extra : null),
              role: extra is Map ? extra['role'] as String? : null,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) {
            final extra = state.extra;
            return HomeShell(profile: extra is UserProfile ? extra : null);
          },
        ),
        GoRoute(
          path: AppRoutes.profileChoice,
          builder: (context, state) => const ProfileChoiceScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text('Page introuvable : ${state.uri}')),
      ),
    );
  }
}
