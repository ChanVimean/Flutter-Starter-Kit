import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/app_storage.dart';

final storageProvider = Provider<AppStorage>((ref) {
  return AppStorage(SharedPreferencesAsync());
});
