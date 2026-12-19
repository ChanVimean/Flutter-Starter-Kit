import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/discovery/presentation/screens/discovery_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import 'routes.dart';

// Navigation configuration
const navTabs = <NavTab>[
  NavTab(
    label: 'Home',
    icon: Iconsax.home_copy,
    activeIcon: Iconsax.home,
    path: AppRoutes.home,
    screen: HomeScreen(),
  ),
  NavTab(
    label: 'Discovery',
    icon: Iconsax.discover_copy,
    activeIcon: Iconsax.discover,
    path: AppRoutes.discovery,
    screen: DiscoveryScreen(),
  ),
  NavTab(
    label: 'Search',
    icon: Iconsax.search_normal_copy,
    activeIcon: Iconsax.search_normal,
    path: AppRoutes.search,
    screen: SearchScreen(),
  ),
  NavTab(
    label: 'Cart',
    icon: Iconsax.shopping_cart_copy,
    activeIcon: Iconsax.shopping_cart,
    path: AppRoutes.cart,
    screen: CartScreen(),
  ),
  NavTab(
    label: 'Settings',
    icon: Iconsax.setting_2_copy,
    activeIcon: Iconsax.setting_2,
    path: AppRoutes.settings,
    screen: SettingsScreen(),
  ),
];

String get defaultLandingRoute => navTabs.first.path;

// Navigation tab model
class NavTab extends AppNavItem {
  const NavTab({
    required super.label,
    required super.icon,
    required super.activeIcon,
    required this.path,
    required this.screen,
  });

  final String path;
  final Widget screen;
}
