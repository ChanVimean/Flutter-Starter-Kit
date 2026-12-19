import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../shared/shared.dart';
import '../providers/onboarding_provider.dart';
import '../router/nav_tabs.dart';
import '../router/routes.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _hasError = false;
  bool _isInitializing = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    if (_isInitializing || _hasNavigated) return;

    _isInitializing = true;

    try {
      await Future<void>.delayed(AppConfig.splashDuration);

      if (!mounted) return;

      // Skip onboarding when disabled.
      if (!AppConfig.enableOnboarding) {
        _navigate(defaultLandingRoute);
        return;
      }

      // Check onboarding status.
      final completed = await ref.read(onboardingProvider.future);

      if (!mounted) return;

      _navigate(completed ? defaultLandingRoute : AppRoutes.onboarding);
    } catch (error) {
      if (!mounted) return;

      debugPrint('Startup error: $error');

      setState(() => _hasError = true);
    } finally {
      _isInitializing = false;
    }
  }

  void _navigate(String location) {
    if (_hasNavigated || !mounted) return;

    _hasNavigated = true;
    context.go(location);
  }

  Future<void> _retry() async {
    if (_isInitializing) return;

    setState(() => _hasError = false);

    ref.invalidate(onboardingProvider);

    _hasNavigated = false;
    await _initialize();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: _retry,
            child: const Text('Unable to load preferences. Retry'),
          ),
        ),
      );
    }

    return const AppSplash();
  }
}
