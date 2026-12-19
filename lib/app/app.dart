import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import 'providers/theme_provider.dart';
import 'router/router.dart';
import 'theme/theme.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);

    if (theme.isLoading) return const SizedBox.shrink();

    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,

      // Theme
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: theme.value ?? ThemeMode.system,

      // Initial screen
      routerConfig: AppRouter.router,
    );
  }
}
