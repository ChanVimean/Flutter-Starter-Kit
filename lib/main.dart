import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/app_di.dart';
import 'core/core.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  AppConfig.validate();

  runApp(ProviderScope(overrides: appDi, child: const MyApp()));
}
