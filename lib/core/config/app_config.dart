abstract final class AppConfig {
  // Application
  static const String appName = String.fromEnvironment('APP_NAME');

  // Features
  static const bool enableOnboarding = bool.fromEnvironment(
    'ENABLE_ONBOARDING',
  );

  static const bool enableApi = bool.fromEnvironment('ENABLE_API');

  // API
  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  // Network
  static const Duration connectTimeout = Duration(
    seconds: int.fromEnvironment('API_CONNECT_TIMEOUT'),
  );

  static const Duration receiveTimeout = Duration(
    seconds: int.fromEnvironment('API_RECEIVE_TIMEOUT'),
  );

  static const Duration sendTimeout = Duration(
    seconds: int.fromEnvironment('API_SEND_TIMEOUT'),
  );

  // Animation
  static const Duration splashDuration = Duration(milliseconds: 1500);
  static const Duration animationDuration = Duration(milliseconds: 300);

  // Environment validation
  static void validate() {
    final errors = <String>[];

    if (appName.trim().isEmpty) {
      errors.add('APP_NAME is required.');
    }

    const booleans = {
      'ENABLE_ONBOARDING': String.fromEnvironment('ENABLE_ONBOARDING'),
      'ENABLE_API': String.fromEnvironment('ENABLE_API'),
    };

    for (final entry in booleans.entries) {
      if (entry.value != 'true' && entry.value != 'false') {
        errors.add('${entry.key} must be true or false.');
      }
    }

    final uri = Uri.tryParse(baseUrl);

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !['http', 'https'].contains(uri.scheme)) {
      errors.add('API_BASE_URL must be a valid HTTP or HTTPS URL.');
    }

    const timeouts = {
      'API_CONNECT_TIMEOUT': connectTimeout,
      'API_RECEIVE_TIMEOUT': receiveTimeout,
      'API_SEND_TIMEOUT': sendTimeout,
    };

    for (final entry in timeouts.entries) {
      if (entry.value.inSeconds <= 0) {
        errors.add('${entry.key} must be a positive integer.');
      }
    }

    if (errors.isNotEmpty) {
      throw StateError(
        'Invalid environment configuration:\n'
        '${errors.join('\n')}\n'
        'Check your .env file and launch configuration.',
      );
    }
  }
}
