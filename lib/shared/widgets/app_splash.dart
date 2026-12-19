import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../core/core.dart';
import 'app_image.dart';

class AppSplash extends StatefulWidget {
  const AppSplash({super.key});

  @override
  State<AppSplash> createState() => _AppSplashState();
}

class _AppSplashState extends State<AppSplash> {
  static const _messages = [
    'Preparing for liftoff...',
    'Warming up the engines...',
    'Almost ready to launch...',
    'Putting things together...',
    'Making things awesome...',
    'Adding a little magic...',
    'Getting everything ready...',
    'Just a tiny moment...',
    'Good things take a second...',
    'Let’s get moving...',
    'Fasten your seatbelt...',
    'Counting down to awesome...',
  ];

  late final String _message = _messages[Random().nextInt(_messages.length)];

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.large,
            children: [
              // Animated launcher icon
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 1200),
                builder: (context, value, child) {
                  final bounce = sin(value * pi * 2).abs() * (1 - value);

                  return Transform.translate(
                    offset: Offset(0, -22 * bounce),
                    child: Transform.scale(
                      scale: 1 + 0.18 * bounce,
                      child: child,
                    ),
                  );
                },
                child: const AppImage(
                  image: AppAssets.launcherIcon,
                  type: ImageType.asset,
                  width: 100,
                  height: 100,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppRadius.extraLarge),
                  ),
                ),
              ),

              // Application name
              Text(
                AppConfig.appName,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Random loading message
              Text(
                _message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
