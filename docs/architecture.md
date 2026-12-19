# Flutter Starter Kit architecture

The starter kit groups code by feature. **Home** is the reference for a feature that fetches data. **Settings** shows how to reuse app-wide preferences. For a static page, start with a screen and add other layers only when the feature needs them.

## Where to make a change

| Task                                            | Start here                                                                                                                                                                      |
| ----------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Change tab order, labels, icons or screens      | [nav_tabs.dart](../lib/app/router/nav_tabs.dart)                                                                                                                                |
| Adjust the floating navigation bar and gestures | [app_bottom_nav.dart](../lib/shared/widgets/app_bottom_nav.dart)                                                                                                                |
| Change the splash or onboarding design          | [app_splash.dart](../lib/shared/widgets/app_splash.dart) or [app_onboarding.dart](../lib/shared/widgets/app_onboarding.dart)                                                    |
| Change startup decisions                        | [splash_screen.dart](../lib/app/screens/splash_screen.dart)                                                                                                                     |
| Register a repository implementation            | [home_di.dart](../lib/app/injection/home_di.dart) and [app_di.dart](../lib/app/app_di.dart)                                                                                     |
| Adapt to a changed product response             | [product_model.dart](../lib/features/home/data/models/product_model.dart) and [product_repository_impl.dart](../lib/features/home/data/repository/product_repository_impl.dart) |
| Change the product layout                       | [home_screen.dart](../lib/features/home/presentation/screens/home_screen.dart) and [product_card.dart](../lib/features/home/presentation/widgets/product_card.dart)             |

## Project layout

Paths in this guide are relative to `lib/` unless otherwise indicated. The tree expands Home once to show the feature layout.

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── app_di.dart
│   ├── injection/
│   ├── providers/
│   ├── router/
│   │   └── groups/
│   ├── screens/
│   └── theme/
├── core/
│   ├── config/
│   ├── constants/
│   ├── extensions/
│   ├── network/
│   ├── providers/
│   ├── storage/
│   ├── utils/
│   └── core.dart
├── features/
│   ├── auth/
│   ├── cart/
│   ├── discovery/
│   ├── home/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repository/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repository/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/
│   │       └── widgets/
│   ├── search/
│   └── settings/
└── shared/
    ├── dialogs/
    ├── widgets/
    └── shared.dart
```

| Area        | Responsibility                                                                                                        |
| ----------- | --------------------------------------------------------------------------------------------------------------------- |
| `main.dart` | Initialize Flutter, validate configuration and install Riverpod overrides.                                            |
| `app/`      | Connect features, own navigation and startup, and define the theme and app-wide state.                                |
| `core/`     | Provide configuration, Dio, error handling, storage, constants and extensions that work independently of any feature. |
| `features/` | Keep each feature’s screens, state, business contracts and data access together.                                      |
| `shared/`   | Provide reusable UI. Widgets receive values and callbacks so developers can replace their design independently.       |

## Feature boundaries

The domain defines what a feature can do and the types it returns. Presentation and data both depend on those definitions. **Neither layer imports the other.** The app connects them through Riverpod.

| Layer         | Owns                                                                 | Dependency rule                                                                                  |
| ------------- | -------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| Domain        | Entities, abstract repository contracts and optional use cases       | Keep it pure Dart. Leave Flutter, Riverpod, Dio and concrete implementations outside.            |
| Data          | Endpoint paths, requests, JSON models and repository implementations | Import domain contracts and core services. Keep UI and presentation providers outside.           |
| Presentation  | Screens, widgets and providers for UI state                          | Use domain types, shared UI and app services. Keep API models and concrete repositories outside. |
| App injection | Riverpod overrides                                                   | Import the provider declaration and the concrete implementation to connect them.                 |

A **use case** is useful when an operation enforces business rules or coordinates multiple repositories. Home only reads products, so its provider calls the repository directly. The `usecases/` folder can stay empty.

## Home as a working example

### How a product reaches the screen

1. `HomeScreen` watches `productsProvider` in [product_provider.dart](../lib/features/home/presentation/providers/product_provider.dart).
2. When `ENABLE_API=false`, the provider returns an empty list. Home displays the disabled state and makes no product request. Startup still validates all required environment values.
3. When enabled, the provider reads the [ProductRepository](../lib/features/home/domain/repository/product_repository.dart) contract and calls `getProducts()`.
4. `ProductRepositoryImpl` calls [ProductRemoteDataSource](../lib/features/home/data/datasources/product_data_source.dart). The source uses the shared Dio client and the path defined in [product_endpoint.dart](../lib/features/home/data/datasources/product_endpoint.dart).
5. The data source parses JSON into `ProductModel` objects. The repository maps each model to a [Product](../lib/features/home/domain/entities/product.dart) entity.
6. Riverpod exposes loading, data or error state. The screen handles retry, refresh, local search and category selection. Each card receives one `Product`.

For example, the API nests the review count under `rating.count`. The card reads `product.ratingCount`. If the API renames the field, update the data layer while keeping the entity and UI stable.

### How Riverpod selects the implementation

The presentation provider declares a dependency on `ProductRepository`. The app supplies the implementation through an override. The essential wiring in `app/injection/home_di.dart` looks like this.

```dart
final homeDi = [
  productRepositoryProvider.overrideWith((ref) {
    final dio = ref.watch(dioProvider);
    final remote = ProductRemoteDataSource(dio);

    return ProductRepositoryImpl(remote);
  }),
];
```

`app/app_di.dart` collects the feature overrides in `appDi`. The root [main.dart](../lib/main.dart) passes that list to `ProviderScope`.

```dart
ProviderScope(
  overrides: appDi,
  child: const MyApp(),
)
```

A test that creates its own Riverpod container must supply its own overrides. Use `homeDi` for the live Home example or override the repository with a test implementation. If the provider reports that the repository has not been injected, check the active scope first.

## Startup and navigation

The app restores the saved theme preference and starts the router at Splash. After the configured delay, Splash checks whether onboarding is enabled and whether the user has completed it. Completing onboarding saves the preference before opening the default tab. Resetting onboarding in Settings lets it appear on the next launch when enabled.

The default destination follows the first entry in `navTabs`. Keep at least one tab and give each tab a unique route path. The shell and bottom bar use the same list, so changing its order updates both.

| Route location under `app/router/` | Purpose                                                                 |
| ---------------------------------- | ----------------------------------------------------------------------- |
| `routes.dart`                      | Central path constants.                                                 |
| `router.dart`                      | Assemble groups, choose the initial location and handle unknown routes. |
| `groups/app_routes.dart`           | Splash and onboarding.                                                  |
| `groups/auth_routes.dart`          | Login and registration demo screens.                                    |
| `groups/shell_routes.dart`         | Build a stateful branch for each tab and preserve its navigation stack. |
| `groups/fullscreen_routes.dart`    | Register standalone screens that should hide the bottom bar.            |

`AppShellScreen` owns branch changes. `AppBottomNav` owns gestures and animation. Likewise, `OnboardingScreen` handles persistence and navigation while `AppOnboarding` calls `onComplete` when its flow ends.

## Adding a feature

For a static page, create `features/<feature>/presentation/screens/<feature>_screen.dart`. Add its path to `app/router/routes.dart`, then register it in the appropriate route group or add it to `nav_tabs.dart` for a main tab.

For an API-backed feature, follow Home’s pattern.

1. Define the entity and abstract repository in `domain/`.
2. Add endpoint paths, a data source and a JSON model in `data/`. Implement the repository and map models to entities there.
3. Declare the repository dependency and UI state provider in `presentation/providers/`.
4. Register the implementation in `app/injection/<feature>_di.dart` and include its overrides in `app/app_di.dart`.
5. Watch the state from the screen. Keep widgets specific to this feature in `presentation/widgets/`.

Use `snake_case.dart` for files, `UpperCamelCase` for types and `lowerCamelCase` for providers. Use relative imports within `lib/`. Keep search text, selected filters and animation state local to their widgets unless multiple screens need to share them.
