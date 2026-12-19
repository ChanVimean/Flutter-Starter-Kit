import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/onboarding_provider.dart';
import '../../../../app/providers/theme_provider.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/theme.dart';
import '../../../../core/core.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _changeTheme(
    BuildContext context,
    WidgetRef ref,
    ThemeMode mode,
  ) async {
    try {
      await ref.read(themeProvider.notifier).setTheme(mode);
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to update theme.')));
    }
  }

  Future<void> _resetOnboarding(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(onboardingProvider.notifier).reset();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Onboarding will appear on the next launch.'),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to reset onboarding.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider).value ?? ThemeMode.system;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            // Appearance
            Text('Appearance', style: context.textTheme.titleMedium),

            const SizedBox(height: AppSpacing.medium),

            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) async {
                await _changeTheme(context, ref, selection.first);
              },
            ),

            const SizedBox(height: AppSpacing.sectionSpacing),

            // Account
            Text('Account', style: context.textTheme.titleMedium),

            const SizedBox(height: AppSpacing.small),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_outline_rounded),
              title: const Text('Login'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () async {
                await context.push<void>(AppRoutes.login);
              },
            ),

            const Divider(),

            // Application
            Text('Application', style: context.textTheme.titleMedium),

            const SizedBox(height: AppSpacing.small),

            if (AppConfig.enableOnboarding)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restart_alt_rounded),
                title: const Text('Reset onboarding'),
                subtitle: const Text('Show onboarding on next launch'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  await _resetOnboarding(context, ref);
                },
              ),

            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.info_outline_rounded),
              title: Text('Application name'),
              subtitle: Text(AppConfig.appName),
            ),
          ],
        ),
      ),
    );
  }
}
