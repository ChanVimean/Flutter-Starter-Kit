import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/shared.dart';
import '../router/nav_tabs.dart';

class AppShellScreen extends StatelessWidget {
  const AppShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _navigate(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        items: navTabs,
        currentIndex: navigationShell.currentIndex,
        onTap: _navigate,
      ),
    );
  }
}
