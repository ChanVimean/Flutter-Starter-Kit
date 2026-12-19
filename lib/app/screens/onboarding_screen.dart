import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/shared.dart';
import '../providers/onboarding_provider.dart';
import '../router/nav_tabs.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _isCompleting = false;

  Future<void> _complete() async {
    if (_isCompleting) return;

    _isCompleting = true;

    try {
      await ref.read(onboardingProvider.notifier).complete();

      if (!mounted) return;

      context.go(defaultLandingRoute);
    } catch (error) {
      if (!mounted) return;

      debugPrint('Onboarding error: $error');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    } finally {
      _isCompleting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppOnboarding(onComplete: _complete);
  }
}
