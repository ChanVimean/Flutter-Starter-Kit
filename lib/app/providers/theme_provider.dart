import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';

final themeProvider = AsyncNotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);

class ThemeNotifier extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final storage = ref.watch(storageProvider);
    final savedTheme = await storage.getString(StorageKeys.themeMode);

    return ThemeMode.values.firstWhere(
      (mode) => mode.name == savedTheme,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    final storage = ref.read(storageProvider);

    await storage.setString(StorageKeys.themeMode, mode.name);

    if (!ref.mounted) return;

    state = AsyncData(mode);
  }
}
