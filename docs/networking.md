# Networking with Dio and Riverpod

Home is the starter kit’s API example. It fetches products from [Fake Store API](https://fakestoreapi.com/) through a shared Dio client. The other demo screens can run without a product request.

## Run the example

Follow [first-run setup](customization.md#first-run) to create `.env`. Complete setup with a valid `APP_ID` first. The catalog is off by default. Change only these two lines in your existing `.env` to enable live products.

```dotenv
ENABLE_API=true
API_BASE_URL=https://fakestoreapi.com
```

Stop any running instance, then press **F5** with **Flutter - Debug** in VS Code or run this command from the project root.

```bash
flutter run --dart-define-from-file=.env
```

Open Home. The initial load requests `GET /products`. Search and category filters run locally on the returned list. Pull down to fetch a fresh list.

Set `ENABLE_API=false` and relaunch to disable product loading. Home returns an empty list and displays **API is disabled**. Startup still requires a valid URL and positive timeout values. There is no sample product fallback.

## Follow a request through Home

| Stage | What happens |
| --- | --- |
| [HomeScreen](../lib/features/home/presentation/screens/home_screen.dart) | Watches `productsProvider` and renders loading, error, empty or product content. |
| [Presentation provider](../lib/features/home/presentation/providers/product_provider.dart) | Checks the feature flag before reading `productRepositoryProvider`. Calls `getProducts()` on the domain contract. |
| [Repository contract](../lib/features/home/domain/repository/product_repository.dart) | Exposes a product list and a product lookup by ID using the [Product entity](../lib/features/home/domain/entities/product.dart). |
| [Repository implementation](../lib/features/home/data/repository/product_repository_impl.dart) | Calls the remote data source and maps each API model to a domain entity. |
| [Remote data source](../lib/features/home/data/datasources/product_data_source.dart) | Uses Dio to request a path from [ProductEndpoint](../lib/features/home/data/datasources/product_endpoint.dart), checks the response shape and parses [ProductModel](../lib/features/home/data/models/product_model.dart). |

**Keep JSON in the data layer.** For example, a product’s review count arrives as `rating.count`. The repository returns a `Product` with `ratingCount`, so the card can use that field without knowing the JSON structure.

## Configure the shared client

[AppConfig](../lib/core/config/app_config.dart) reads the base URL and timeouts from the build environment. Keep the host in `API_BASE_URL` and feature paths in the endpoint file. Including `/products` in both places duplicates the path.

| Environment key | Dio option | Unit |
| --- | --- | --- |
| `API_BASE_URL` | `baseUrl` | Absolute HTTP or HTTPS URL |
| `API_CONNECT_TIMEOUT` | `connectTimeout` | Seconds |
| `API_SEND_TIMEOUT` | `sendTimeout` | Seconds |
| `API_RECEIVE_TIMEOUT` | `receiveTimeout` | Seconds |

[DioClient.create()](../lib/core/network/dio_client.dart) sets the JSON response type, sends an `Accept: application/json` header and registers [ApiInterceptor](../lib/core/network/api_interceptor.dart). [dioProvider](../lib/core/providers/dio_provider.dart) owns the client and calls `dio.close()` on disposal. Reuse the provider when adding another remote data source.

The interceptor logs methods, status codes and error types in debug builds. It omits headers, URLs and payloads. If your backend requires authentication, attach the current session’s authorization header in `onRequest` for trusted API destinations only. Keep the existing forwarding calls. The demo login form does not create a session.

## Connect the repository

The presentation layer declares the repository provider against the domain interface. [Home injection](../lib/app/injection/home_di.dart) supplies the concrete implementation.

```dart
final homeDi = [
  productRepositoryProvider.overrideWith((ref) {
    final dio = ref.watch(dioProvider);
    final remote = ProductRemoteDataSource(dio);

    return ProductRepositoryImpl(remote);
  }),
];
```

[app_di.dart](../lib/app/app_di.dart) collects these overrides. [main.dart](../lib/main.dart) installs them on the root `ProviderScope`. A separate test container needs its own registration, for example `ProviderContainer.test(overrides: homeDi)`.

## Extend the example

Home already includes two operations. Use the second as a reference when adding a detail screen.

| Operation | Request | Data source result | Repository result |
| --- | --- | --- | --- |
| `getProducts()` | `GET /products` | `List<ProductModel>` | `List<Product>` |
| `getProductById(1)` | `GET /products/1` | `ProductModel` | `Product` |

Both operations are asynchronous. The catalog uses the list operation. To try the existing single-product lookup in an async provider with API mode enabled, call the repository directly.

```dart
final repository = ref.read(productRepositoryProvider);
final product = await repository.getProductById(1);
```

This direct call bypasses the list provider’s `ENABLE_API` check. Apply the same guard in any new provider that should respect disabled mode.

For a new endpoint on your own backend, make changes in this order.

1. Add the relative path to `product_endpoint.dart`. Use Dio’s `queryParameters` for filters and pagination.
2. Add a method to `product_data_source.dart`. Check whether the response is a list, an object or a wrapper such as `{"items": [...]}` before parsing.
3. Declare the operation on `ProductRepository` using domain types. Implement it in `ProductRepositoryImpl` and reuse the existing model-to-entity mapping.
4. Call the contract from a presentation provider. Keep the screen independent of Dio and the API model. An additional method on the existing repository needs no new injection registration.

## Errors and refresh

The interceptor forwards failures. The data source converts Dio failures through [ApiException.fromDio](../lib/core/network/api_exception.dart) and reports invalid product shapes separately. The provider disables automatic retries. The screen can show a short error message and let the user retry.

| Situation | Action |
| --- | --- |
| User taps Retry | Call `ref.invalidate(productsProvider)` to reload the watched provider. |
| User pulls to refresh | Await `ref.refresh(productsProvider.future)` so the indicator tracks the request. Handle a rejected future while the provider exposes its error state. |
| API returns `[]` | Show an empty state. A successful empty list is valid. |
| Request is cancelled | If you add request cancellation, check `ApiException.isCancelled` before showing a failure message. |

## Run the live test

Set `ENABLE_API=true` and use the Fake Store base URL. Run the [live products test](../test/features/home/products_api_test.dart) separately from the ordinary test suite.

```bash
flutter test --dart-define-from-file=.env --dart-define=RUN_LIVE_TESTS=true test/features/home/products_api_test.dart
```

The test expects a reachable service and a nonempty product list. A skipped test usually means the opt-in flag was omitted. If the repository reports that it has not been injected, check the test container’s overrides. If parsing fails after changing the base URL, compare the new response shape and field types with `ProductModel.fromJson`.
