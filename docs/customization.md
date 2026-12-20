# Customize the Flutter Starter Kit

Start with the app name, launcher icon and brand color. Then choose which demo screens to keep. All file paths below start at the repository root. For the reasoning behind the folder layout, see [Architecture](architecture.md).

## First run

Follow [Quick start](../README.md#quick-start). With **Flutter - Debug**, the first F5 creates a missing `.env` and stops. Set `APP_NAME` and `APP_ID`, save and press F5 again. Edit local `.env` only. The tracked `.env.example` supplies defaults for fresh clones. Setup never overwrites an existing `.env`. For older clones, add `APP_ID` to your existing file.

The supplied VS Code launch configurations apply setup on each full launch. Other editors and terminal users should run `dart bin/setup.dart` after changing the app identity or launcher image. Stop and relaunch after any environment change. Keep Dart and Flutter on PATH.

| Command from the project root | Result |
| --- | --- |
| `dart bin/setup.dart` | Create missing `.env` and stop, or apply an existing configuration |
| `dart bin/setup.dart --dry-run` | Validate settings and preview pending app and icon changes without writing |
| `dart bin/setup.dart --check` | Exit nonzero on invalid settings or pending identity or icon changes |
| `dart bin/setup.dart --reset` | Restore the last app settings snapshot. Keep `.env`, the source PNG and generated icons |

Setup keeps one local snapshot in `.starter-setup/last.json`, ignored by Git. Identical runs preserve the snapshot. Reset refuses to overwrite files edited afterward. Update your local settings before launching again or VS Code will reapply them. Reset leaves installed apps, saved preferences, dependency downloads and build caches alone. Use `flutter clean` only to clear stale build artifacts. If dependency resolution fails, retry `flutter pub get` after correcting the error.

### Choose an identity

Edit the existing lines in `.env`. This example also renames the Dart package.

```dotenv
APP_NAME=Eternal
APP_ID=eternal
DART_PACKAGE=eternal_ui
```

A short ID replaces only the last segment of each existing platform ID. A full ID such as `com.yourcompany.eternal` sets both. Use lowercase letters and digits in the ID. Save underscores for the Dart package. Keep the template’s `DART_PACKAGE=flutter_starter_kit` for the original package, or leave the value empty to skip renaming. After a rename, keep the new value on subsequent runs.

## Environment

Use plain `KEY=value` lines with comments on separate lines. Keep the API URL and positive integer timeouts even when the API is off.

| Setting | What changes |
| --- | --- |
| `APP_NAME` | Flutter title, splash, Settings and both launcher labels |
| `APP_ID` | Required lowercase suffix or full reverse-domain ID. Each segment starts with a letter and uses letters and digits. |
| `DART_PACKAGE` | Optional snake_case package name. Updates pubspec and matching Dart package references. |
| `ENABLE_ONBOARDING` | Defaults to false. Enable to check the saved onboarding preference |
| `ENABLE_API` | Defaults to false. `true` loads products from the API. `false` shows the disabled state without a product request. |
| `API_BASE_URL` | Base URL for Dio. Home adds `/products`, so keep that path out of the base URL. |
| `API_CONNECT_TIMEOUT`, `API_RECEIVE_TIMEOUT`, `API_SEND_TIMEOUT` | Time limits for connecting, receiving and sending |

Keep local values in `.env` and share public defaults through `.env.example`. Values compiled into an app can be read from the distributed build. Keep private credentials on your server.

## Rename and rebrand

### App names and identifiers

Setup edits the Android application ID and launcher label. The Kotlin namespace and MainActivity stay together, so the source files can keep their existing package. On iOS it updates the Runner and RunnerTests IDs across Debug, Profile and Release, plus the display and bundle names. Signing and provisioning remain project-specific.

Only use automatic setup with the supplied Android Kotlin DSL and iOS Runner layout. Review the setup script before adding flavors or extra targets. Desktop and web identifiers are outside its scope. Commit the generated project changes for your team. Share the agreed public identity values through `.env.example` for an existing app so contributors use the same settings.

### Launcher icon

Replace [launcher_icon.png](../assets/images/launcher_icon.png) with a square PNG. A 1024 × 1024 image is recommended. The splash screen uses the same file. Keep the existing path and filename.

Stop the app and press **F5** with **Flutter - Debug**. For a terminal launch, use the same two commands after every icon change.

```bash
dart bin/setup.dart
flutter run --dart-define-from-file=.env
```

[Setup](../bin/setup.dart) runs `flutter_launcher_icons` on the first configured launch. It compares the PNG contents with `.dart_tool/starter_setup/last-launcher.png`, a local copy of the last successful input. A new image, missing cache, missing Android xxxhdpi icon or missing iOS 1024px icon triggers generation. Renaming the app alone leaves the icons unchanged.

| Situation | What to do |
| --- | --- |
| Preview pending changes | Run `dart bin/setup.dart --dry-run`. |
| Generation failed | Check the reported error and source PNG, then rerun setup. App identity changes may already have been applied. |
| Other icon sizes are missing or generator options changed | Delete only `.dart_tool/starter_setup/last-launcher.png` and rerun setup to force regeneration. |
| Restore a previous icon | Restore the previous source PNG and rerun setup. The settings reset command leaves icons alone. |

If you move the source image, update `iconSource` in [setup.dart](../bin/setup.dart), `flutter_launcher_icons.image_path` and the asset declaration in [pubspec.yaml](../pubspec.yaml), and `AppAssets.launcherIcon` in [app_assets.dart](../lib/core/constants/app_assets.dart).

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
