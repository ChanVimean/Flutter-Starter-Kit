# Customize the Flutter Starter Kit

Start with the app name, launcher icon and brand color. Then choose which demo screens to keep. All file paths below start at the repository root. For the reasoning behind the folder layout, see [Architecture](architecture.md).

## First run

From the project root, copy the example once. The command below preserves an existing `.env`.

```bash
flutter pub get
cp -n .env.example .env
flutter run --dart-define-from-file=.env
```

In VS Code, open the project root and use **Run** with the supplied workspace settings. After editing `.env`, stop the app and launch it again.

Keep all seven keys from [.env.example](../.env.example). [AppConfig](../lib/core/config/app_config.dart) validates them at startup, including the API URL and timeouts when API mode is off. Use lowercase `true` or `false` and positive whole seconds for timeouts.

| Setting | What changes |
| --- | --- |
| `APP_NAME` | Flutter app title and the name shown on the demo splash and Settings screens |
| `ENABLE_ONBOARDING` | Whether startup checks the saved onboarding preference |
| `ENABLE_API` | `true` loads products from the API. `false` shows the disabled state without a product request. |
| `API_BASE_URL` | Base URL for Dio. Home adds `/products`, so keep that path out of the base URL. |
| `API_CONNECT_TIMEOUT`, `API_RECEIVE_TIMEOUT`, `API_SEND_TIMEOUT` | Time limits for connecting, receiving and sending |

Keep local values in `.env` and share public defaults through `.env.example`. Values compiled into an app can be read from the distributed build. Keep private credentials on your server.

## Rename and rebrand

### App names and identifiers

Changing `APP_NAME` leaves the installed app’s launcher label and platform identifiers unchanged. For a new app, review each target you plan to ship.

| Target | Where to edit |
| --- | --- |
| Android launcher label | Set `android:label` in `android/app/src/main/AndroidManifest.xml`. If it references a string resource, update that resource. |
| Android application ID | Set `applicationId` in `android/app/build.gradle.kts` or `build.gradle`. If you change the namespace too, update the package declaration and folder path for `MainActivity`. |
| iOS name and bundle ID | Open `ios/Runner.xcworkspace` in Xcode. Select the **Runner** target, then **General → Identity**. Review **Display Name** and **Bundle Identifier**. Check `CFBundleDisplayName` in `ios/Runner/Info.plist` if the old label remains. |
| Dart package name | If you rename `flutter_starter_kit` in [pubspec.yaml](../pubspec.yaml), update matching `package:flutter_starter_kit/` imports, including tests. Run `flutter pub get` again. |

### Launcher icon

Replace [launcher_icon.png](../assets/images/launcher_icon.png) with a square PNG. Keep the filename to reuse it on the Flutter splash screen. Regenerate the platform icons and rebuild the app.

```bash
dart run flutter_launcher_icons
```

If you change the image path, update both `flutter_launcher_icons.image_path` in `pubspec.yaml` and `AppAssets.launcherIcon` in [app_assets.dart](../lib/core/constants/app_assets.dart). Include the new directory under `flutter.assets` if necessary.

### Theme and typography

| Change | File |
| --- | --- |
| Brand seed, backgrounds and surfaces | [app_colors.dart](../lib/app/theme/app_colors.dart) |
| Light and dark theme construction | [app_theme.dart](../lib/app/theme/app_theme.dart) |
| Screen padding and gaps | [app_spacing.dart](../lib/app/theme/app_spacing.dart) |
| Corner radii | [app_radius.dart](../lib/app/theme/app_radius.dart) |

Change `AppColors.primary` first. Material 3 derives the scheme from that seed, so `context.colors.primary` can differ from the exact brand hex. Use theme colors for controls and text. Check both light and dark modes in Settings.

The kit uses default typography. To bundle a custom font, add the actual files and merge a `fonts` entry under the existing `flutter` key in `pubspec.yaml`.

```yaml
  fonts:
    - family: MyFont
      fonts:
        - asset: assets/fonts/MyFont-Regular.ttf
        - asset: assets/fonts/MyFont-Bold.ttf
          weight: 700
```

Set `fontFamily: 'MyFont'` in the shared `ThemeData` builder in `app_theme.dart`. Run `flutter pub get` and restart.

## Customize startup

| Task | Change |
| --- | --- |
| Replace the splash artwork or loading messages | Edit [app_splash.dart](../lib/shared/widgets/app_splash.dart). The `_messages` list supplies one random message per splash. Keep it nonempty or remove the message picker. |
| Adjust the delay | Change `AppConfig.splashDuration`. The default delay is 1.5 seconds. A shorter delay can cut off the 1.2-second icon animation. |
| Replace onboarding | Edit [app_onboarding.dart](../lib/shared/widgets/app_onboarding.dart). Connect the final action to `onComplete`. A Skip button can use the same callback. |
| Replay onboarding | With onboarding enabled, choose **Settings → Reset onboarding** and relaunch. |
| Bypass onboarding | Set `ENABLE_ONBOARDING=false` and relaunch. This preserves the saved completion flag. |

The design widgets can change independently. [SplashScreen](../lib/app/screens/splash_screen.dart) chooses the destination, and [OnboardingScreen](../lib/app/screens/onboarding_screen.dart) saves completion before navigating.

## Change tabs and remove demo screens

Edit [nav_tabs.dart](../lib/app/router/nav_tabs.dart) to change tab order, labels, icons and destinations. The **first tab is the landing screen**. Keep at least one tab and use a unique path for each.

For example, to open on Discovery, move its entire `NavTab` entry above Home. Keep each entry’s screen and path together. Restart the app and complete onboarding if prompted. Both the first navigation item and the initial destination should now be Discovery.

- To add a tab, declare its path in [routes.dart](../lib/app/router/routes.dart), import the new screen in `nav_tabs.dart`, and add its `NavTab` entry. [shell_routes.dart](../lib/app/router/groups/shell_routes.dart) builds the branches from that list.
- To open a standalone screen without the bottom bar, register it in [fullscreen_routes.dart](../lib/app/router/groups/fullscreen_routes.dart).
- To change the glass effect, spacing or gestures, edit [app_bottom_nav.dart](../lib/shared/widgets/app_bottom_nav.dart).

### Remove a feature cleanly

1. Remove its tab or route registration and the associated import. For Login and Register, also remove the Login action in Settings.
2. Search for references to the old route and remove unused constants from `routes.dart`.
3. If removing Home, remove `homeDi` and its import from [app_di.dart](../lib/app/app_di.dart). Remove [home_di.dart](../lib/app/injection/home_di.dart) and update or remove the Home API test.
4. Remove the feature directory once references are gone. Run `flutter analyze` and launch the app to check startup and tab order.

The Login and Register forms are navigation demos. Replace their button handlers before using them for authentication.

## Final check

Run `flutter analyze` and `flutter test`. Launch with your environment file, switch themes, restart, and confirm the intended tab opens. The live Home API test is opt-in and requires `ENABLE_API=true`.

For platform details, see Flutter’s [Android](https://docs.flutter.dev/deployment/android), [iOS](https://docs.flutter.dev/deployment/ios) and [custom font](https://docs.flutter.dev/cookbook/design/fonts) guides.
