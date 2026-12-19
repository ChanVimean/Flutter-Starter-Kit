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

Use **Use this template** on GitHub and clone your new repository. You’ll need Flutter with Dart `^3.14.3` and a connected device or running simulator.

From the project root on macOS or Linux, run these commands once.

```bash
flutter pub get
cp -n .env.example .env
```

In VS Code, open the project root, select your device and press **Run**. To launch from a terminal, use the following command.

```bash
flutter run --dart-define-from-file=.env
```

On first launch, tap **Get Started** to open Home. To replay onboarding, choose **Settings → Reset onboarding** and relaunch the app.

### Try the product catalog

Set these two values in your local `.env` and leave the other five keys in place.

```dotenv
ENABLE_API=true
API_BASE_URL=https://fakestoreapi.com
```

Stop the app and run it again to apply the changes. Home fetches products from [Fake Store API](https://fakestoreapi.com). Search and category filters work on the loaded list. Pull down to refresh.

Set `ENABLE_API=false` to work without product requests. Home shows a disabled state with no sample products.

> **Startup configuration error?** Keep all seven keys from [.env.example](.env.example), even with the API disabled. Put comments on separate lines. If every key is missing, check that your launch command includes `--dart-define-from-file=.env`.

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
