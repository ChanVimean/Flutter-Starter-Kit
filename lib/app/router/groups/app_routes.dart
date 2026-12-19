import 'package:go_router/go_router.dart';

import '../../screens/onboarding_screen.dart';
import '../../screens/splash_screen.dart';
import '../routes.dart';

final List<RouteBase> appRoutes = [
  // Splash
  GoRoute(
    path: AppRoutes.splash,
    builder: (context, state) => const SplashScreen(),
  ),

  // Onboarding
  GoRoute(
    path: AppRoutes.onboarding,
    builder: (context, state) => const OnboardingScreen(),
  ),
];
