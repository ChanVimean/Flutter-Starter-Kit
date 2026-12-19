# Changelog

## 1.0.0 — Unreleased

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
