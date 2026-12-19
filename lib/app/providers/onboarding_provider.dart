import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core.dart';

final onboardingProvider = AsyncNotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);

class OnboardingNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final storage = ref.watch(storageProvider);

    return await storage.getBool(StorageKeys.onboardingCompleted) ?? false;
  }

  // Complete or skip onboarding
  Future<void> complete() async {
    final storage = ref.read(storageProvider);

    await storage.setBool(StorageKeys.onboardingCompleted, true);

    if (!ref.mounted) return;

    state = const AsyncData(true);
  }

  // Reset onboarding
  Future<void> reset() async {
    final storage = ref.read(storageProvider);

    await storage.remove(StorageKeys.onboardingCompleted);

    if (!ref.mounted) return;

    state = const AsyncData(false);
  }
}
