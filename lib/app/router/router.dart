import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'groups/app_routes.dart';
import 'groups/auth_routes.dart';
import 'groups/fullscreen_routes.dart';
import 'groups/shell_routes.dart';
import 'nav_tabs.dart';
import 'routes.dart';

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,

    // Route groups
    routes: [...appRoutes, ...authRoutes, ...shellRoutes, ...fullscreenRoutes],

    // Unknown route
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => context.go(defaultLandingRoute),
          child: const Text('Page not found. Go home'),
        ),
      ),
    ),
  );
}
