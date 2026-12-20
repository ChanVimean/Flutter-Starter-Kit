# Flutter Starter Kit

Start a Flutter app with first-launch onboarding, saved theme preferences and five configurable tabs. Build screens without a backend, or enable the Home catalog to see how Riverpod and Dio work together.

[Quick start](#quick-start) · [Customization](docs/customization.md) · [Architecture](docs/architecture.md) · [Networking](docs/networking.md)

<p align="center">
  <img src="docs/screenshots/home-light.webp" width="30%" alt="Home with product search and category filters in light mode">
  <img src="docs/screenshots/home-dark.webp" width="30%" alt="The same product grid in dark mode">
  <img src="docs/screenshots/settings.webp" width="30%" alt="Settings with theme selection and onboarding reset">
</p>

The catalog screenshots show API mode. The starter opens with product requests disabled by default.

## Quick start

On GitHub, choose **Use this template** and clone your new repository. Install Flutter with Dart `^3.14.3` and select a device or simulator.

### VS Code

1. Open the project root. In **Run and Debug**, select **Flutter - Debug** and press **F5**. If `.env` is missing, setup creates it from [.env.example](.env.example) and deliberately stops the first launch.
2. Open `.env` and edit the existing lines below. Choose your own name and a unique ID. Keep the other settings in the file.
3. Optionally, replace [launcher_icon.png](assets/images/launcher_icon.png) with your own square PNG. Keep the filename. The starter icon works as-is.
4. Save and press **F5** again. Setup applies the app settings, fetches dependencies when needed and generates Android and iOS launcher icons.

```dotenv
APP_NAME=Eternal
APP_ID=eternal
```

On a fresh clone, `eternal` becomes `com.example.eternal`. Use a full ID such as `com.yourcompany.eternal` to set your own prefix. Give separate apps different IDs so they can coexist. Keep the same ID when updating an installed app.

### Terminal

From the repository root, run `dart bin/setup.dart` once to create a missing `.env`. Set `APP_NAME` and `APP_ID`, optionally replace the icon, then run these commands.

```bash
dart bin/setup.dart
flutter run --dart-define-from-file=.env
```

After changing the icon or app identity, stop the app and press **F5** again or repeat the two terminal commands. Setup skips icon generation when the image is unchanged and the cached input and expected outputs are present. See [Launcher icon](docs/customization.md#launcher-icon) for troubleshooting.

**Already have a local environment file?** Setup preserves it. Add `APP_ID` if it is missing. See [Customization](docs/customization.md#first-run) for optional Dart package renaming, preview and rollback.

Onboarding and product requests are off by default. To show the welcome screen on first launch, set `ENABLE_ONBOARDING=true`. To see it again, choose **Settings → Reset onboarding** and relaunch.

### Try the product catalog

Set these two values in your local `.env` and keep the other settings.

```dotenv
ENABLE_API=true
API_BASE_URL=https://fakestoreapi.com
```

Stop the app and run it again to apply the changes. Home fetches products from [Fake Store API](https://fakestoreapi.com). Search and category filters work on the loaded list. Pull down to refresh.

Set `ENABLE_API=false` to work without product requests. Home shows a disabled state with no sample products.

> **Startup configuration error?** Keep all required settings from [.env.example](.env.example), even with the API disabled. Put comments on separate lines. If every key is missing, check that your launch command includes `--dart-define-from-file=.env`.

## Make it yours

| Change                                  | Where to start                                                       |
| --------------------------------------- | -------------------------------------------------------------------- |
| App name and onboarding switch          | `APP_NAME` and `ENABLE_ONBOARDING` in `.env`                         |
| Tab order, labels, icons and screens    | `lib/app/router/nav_tabs.dart` — the first tab is the landing screen |
| Brand colors, spacing and corner radius | `lib/app/theme/`                                                     |
| Splash and onboarding layouts           | `lib/shared/widgets/app_splash.dart` and `app_onboarding.dart`       |
| Product grid and cards                  | `lib/features/home/presentation/`                                    |

<details>
<summary>Preview onboarding and login</summary>

<p align="center">
  <img src="docs/screenshots/onboarding.webp" width="32%" alt="Welcome screen with a Get Started button">
  <img src="docs/screenshots/login.webp" width="32%" alt="Demo login form with email and password fields">
</p>

</details>

Login and Register demonstrate form layouts and navigation. They do not authenticate users or create sessions. Discovery, Search and Cart are static screens you can replace independently.

## Developer guides

- [Customization](docs/customization.md) covers branding, navigation, themes and startup behavior.
- [Architecture](docs/architecture.md) follows a product from the API to the screen. Riverpod overrides in `lib/app/injection/` connect the repository implementation to its domain interface.
- [Networking](docs/networking.md) explains Dio configuration, error handling and the optional live API test.

## Project checks

```bash
flutter analyze
flutter test
```

The live catalog test is opt-in. See [Networking](docs/networking.md) for the command.

[Changelog](CHANGELOG.md) · [MIT License](LICENSE) © 2026 Chan Vimean
