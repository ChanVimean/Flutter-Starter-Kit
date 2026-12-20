# Changelog

## 1.0.1 — Unreleased

### Added

- [Dart setup command](bin/setup.dart) for Android and iOS launcher names, application IDs and optional Dart package renaming.
- Preview, configuration checks and a local snapshot to undo the most recent setup changes.
- A VS Code pre-launch task for Debug, Profile and Release.

### Changed

- First launch creates a missing `.env` and pauses for configuration. Existing files are preserved. **Upgrading from 1.0.0?** Add `APP_ID` to your local file before launching. Use your existing full ID to retain the same installation when both platforms share an ID.
- New clones default to onboarding and product requests disabled.
- Updated the [quick start](README.md#quick-start), [customization guide](docs/customization.md) and [networking guide](docs/networking.md).

## 1.0.0

Initial release of Flutter Starter Kit. Home demonstrates the full path from a Dio request to a Flutter screen. The other demo screens can be replaced independently.

### Added

- Feature-first structure with separate data, domain and presentation layers. Home uses a repository interface and Riverpod overrides to connect the layers.
- Material 3 light, dark and system themes. Settings saves the selected mode across launches.
- Animated splash screen and first-launch onboarding with a configurable delay and a reset option in Settings.
- GoRouter navigation with independent tab stacks, an animated floating bottom bar and one configuration for tab order, labels, icons and the default landing screen.
- Optional Fake Store API catalog with local search, category filters, pull-to-refresh and retry. The example configuration disables product requests by default.
- Shared Dio client with configurable timeouts, debug logging and error handling.
- Static Discovery, Search and Cart screens, plus Login and Register forms that demonstrate navigation without an authentication backend.
- Environment validation, an `.env.example` template and VS Code launch settings.
- A navigation configuration test and an opt-in live API test.
- Guides to [architecture](docs/architecture.md), [customization](docs/customization.md) and [networking](docs/networking.md).
