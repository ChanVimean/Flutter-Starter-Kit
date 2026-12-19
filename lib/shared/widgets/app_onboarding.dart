import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../core/core.dart';

class AppOnboarding extends StatelessWidget {
  const AppOnboarding({super.key, required this.onComplete});

  final Future<void> Function() onComplete;

  @override
  Widget build(BuildContext context) {
    // Customize the onboarding UI here.
    // Call onComplete when onboarding is finished or skipped.

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.large,
              children: [
                Text('Welcome', style: context.textTheme.headlineMedium),
                FilledButton(
                  onPressed: onComplete,
                  child: const Text('Get Started'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
