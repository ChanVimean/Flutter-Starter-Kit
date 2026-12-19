import 'package:go_router/go_router.dart';

import '../../screens/app_shell_screen.dart';
import '../nav_tabs.dart';

final List<RouteBase> shellRoutes = [
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        AppShellScreen(navigationShell: navigationShell),
    branches: [
      for (final tab in navTabs)
        StatefulShellBranch(
          routes: [
            GoRoute(path: tab.path, builder: (context, state) => tab.screen),
          ],
        ),
    ],
  ),
];
