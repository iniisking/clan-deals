# Clan Deals

Flutter app for browsing deals, managing a cart, and saving favourites. Data is loaded from a remote API; cart and favourites are persisted locally. The app handles offline mode and shows connectivity toasts.

---

## Features

- **Home**: Paginated product grid from the get_deals API, search filter, pull-to-refresh. Loading, empty, error, and no-network states with retry.
- **Product details**: Full-screen product view, quantity selector, add to bag, favourite toggle. No-network state with retry.
- **Cart (Orders tab)**: List of cart items, quantity controls, remove item, clear cart, order summary. Empty state with CTA to home. Offline banner when disconnected.
- **Favourites**: Grid of saved items, remove from favourites, tap to open product details. Empty state and offline banner.
- **Profile**: Theme toggle (light/dark), default user display. No auth; profile is local-only.
- **Connectivity**: Connectivity service initialised at startup. Toasts on "You are offline" and "Back online". No-network and error states with retry on home and product details.

Screenshots:

![Home screen](assets/images/readme/home_screen.png)

![Product details](assets/images/readme/product_details_screen.png)

![Cart](assets/images/readme/cart_screen.png)

![Favourites](assets/images/readme/like_screen.png)

![Profile](assets/images/readme/profile_screen.png)

---

## Architecture

The code is split into:

- **Domain**: Entities and repository contracts (e.g. `Deal`, `DealsRepository`). No Flutter or external packages.
- **Data**: Implementations (e.g. `DealsRepositoryImpl`), remote datasource (HTTP get_deals), models (e.g. `DealModel`).
- **Services**: App-level services used by controllers: `ConnectivityService`, `DealsService` (wraps deals repo), `CartService`, `FavoritesService`, `StorageService`. Persistence for cart and favourites is via SharedPreferences (keyed by a local guest UID from `utils/local_uid.dart`). No auth service.
- **Controller**: UI state and business flow. `HomeProductsController` (products, pagination, load error, retry), `CartController`, `FavoritesController`, `ConnectivityController`, `ThemeController`, `CartTabNavigator`. All use `ChangeNotifier` and are provided with Provider.
- **View**: Screens under `view/screens/`, shared widgets under `view/widgets/`, constants (colors, theme, text) under `view/constants/`. Reusable state widgets (empty, no-network, error with retry, offline banner) live in `view/widgets/state_widgets.dart`.
- **Model**: App-specific models (e.g. `CartItem`, `FavoriteItem`) used by services and controllers.
- **Utils**: Formatting (e.g. `price_format`), logging (`logger`), local UID for cart/favourites (`local_uid`).

Flow: Screen uses `Provider`/`Consumer` to read controllers; controllers call services or repositories; services use data layer or local storage. No business logic in widgets beyond wiring and one-off callbacks.

---

## State management

**Provider** is used for all global UI state:

- `ThemeController`: dark/light mode, persisted with SharedPreferences.
- `ConnectivityController`: online/offline from `ConnectivityService`, exposes `isConnected` and triggers toasts on change.
- `CartController`: cart items, totals, add/remove/update quantity; uses `CartService` and listens to its stream for sync.
- `FavoritesController`: favourite items, toggle/remove; uses `FavoritesService` and its stream.
- `HomeProductsController`: product list, pagination, load/error/retry; uses `DealsService` (deals repo). Errors are surfaced and shown with retry (no connectivity pre-check).
- `CartTabNavigator`: one-off “navigate to cart” request from product details or floating button.

State is updated in controllers via `notifyListeners()`; connectivity toasts are scheduled with `addPostFrameCallback` so they run after build.

---

## Packages

| Package                  | Use                                                 |
| ------------------------ | --------------------------------------------------- |
| `provider`               | State management (ChangeNotifierProvider, Consumer) |
| `connectivity_plus`      | Network status and stream                           |
| `http`                   | get_deals API calls                                 |
| `shared_preferences`     | Theme preference, cart and favourites persistence   |
| `flutter_screenutil`     | Responsive layout (design size 375x812)             |
| `google_fonts`           | Inter, Permanent Marker                             |
| `liquid_pull_to_refresh` | Pull-to-refresh on home                             |
| `fluttertoast`           | Toasts (e.g. connectivity, add to cart)             |
| `shimmer`                | Loading placeholders                                |
| `flutter_svg`            | Bottom nav icons                                    |
| `badges`                 | Cart count badge                                    |
| `intl`                   | Number/price formatting                             |
| `logger`                 | App logging                                         |
| `path_provider`, `path`  | Log file path                                       |
| `flutter_gen`            | Asset codegen (`gen/assets.gen.dart`)               |

Firebase is not used; the app is UI + API + local persistence only.

---

## How to run the app

1. Clone the repo and open the project folder.
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Connect a device or start an emulator (Android Studio / Xcode).
4. Run the app:
   ```bash
   flutter run
   ```
   To run on a specific device: `flutter devices` then `flutter run -d <device_id>`.

No env files or API keys are required for the current get_deals endpoint. If you add auth or other backends, configure them as needed.

---

## How to build an APK (Android)

1. From the project root, build a release APK:

   ```bash
   flutter build apk
   ```

   The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

2. To build a split APK per ABI (smaller per-device installs):

   ```bash
   flutter build apk --split-per-abi
   ```

   Outputs go to the same folder (e.g. `app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk`, `app-x86_64-release.apk`).

3. To build an App Bundle for Play Store (recommended):
   ```bash
   flutter build appbundle
   ```
   The AAB is at `build/app/outputs/bundle/release/app-release.aab`.

---

## Written answers

### State management choice

I chose Provider because it fits the size of the app and the team: one place to read and update state, no code generation, and it’s easy to explain. Controllers are plain `ChangeNotifier` classes, so they can be tested without the widget tree. I didn’t need the extra structure of Bloc for this project(a bit too complex).

If the app grew to 50+ screens, I’d keep Provider but narrow what each provider owns: one controller per feature or flow (for example one for checkout, one for search), and avoid a single “app state” object. I’d consider `MultiProvider` with a clear list of providers per route or feature module so that only the relevant part of the tree rebuilds. If we hit limits (for example too many rebuilds or hard-to-follow dependency chains), I’d consider moving the most complex flows to something like Riverpod or Bloc for clearer scoping and testability, while keeping Provider for simple global state (like the features for theme, connectivity).

---

### Architecture decisions

I structured the code so that UI only talks to controllers, and controllers talk to services or repositories. The deals API is behind a repository interface and a datasource, so the rest of the app doesn’t depend on HTTP or the API shape. Cart and favourites are handled by services that abstract SharedPreferences and expose streams so the controllers can stay in sync. That keeps screens dumb and keeps persistence and API details out of the view layer.

Folder structure follows that way as well : `domain` for contracts and entities, `data` for implementations and HTTP, `services` for app-wide services, `controller` for state, `view` for screens and widgets, `model` for app models like cart/favourite items, and `utils` for formatting and logging. Responsibility separation is: view = layout and user input; controller = when to load, what to show, retry; service = how to load or save; data/domain = where data comes from and what it looks like.

---

### Performance considerations

**List with 10,000+ items:** I wouldn’t render all 10,000 at once. I’d keep the current pagination (load a page then append on scroll) and add list virtualization so only visible items are built (for example `ListView.builder` or a lazy list that disposes off screen items). I’d also cap in memory list size (e.g. keep the last N pages and drop the oldest) or move to a cursor based or key based pagination so we don’t hold the full list in memory.

**Image optimization:** I’d use a cached network image package (`cached_network_image` or the existing `flutter_cache_manager`) so images are stored on disk and not re downloaded every time it loads. I’d request appropriately sized images from the backend if the API supports it (e.g. width/height or size hint). For very long lists I’d load images only when the item is near or in the viewport (e.g. by coupling image load to the same scroll position that triggers pagination), and use placeholders or low res previews where available.

**Offline mode:** I already implemented a form of offline mode in the app, currently connectivity is checked before fetching deals, and I show a no network state and retry instead of failing silently. Cart and favourites are stored in SharedPreferences, so they work offline. To go further I’d add a local cache for deals (e.g. SQLite or a simple JSON cache) and a “last fetched” policy: when offline, show cached deals and mark the screen as “offline showing cached data”; when back online, refresh in the background and then update the UI. I’d keep the same structure: a service (or repository implementation) that decides “read from cache or network” and the controller only asks for data and handles loading/error/retry states. Also I’d add an offline queue for mutations (e.g. “add to cart” or “sync favourites”) so they can be replayed when the user is back online, similar to an offline queue service I’ve used elsewhere.

**Architecture changes for offline:** I’d introduce a data source or repository layer that can read/write from both network and local cache (e.g. “try network, on failure or no connectivity read from cache”). The domain and controllers wouldn’t need to know whether data came from cache or network; they’d just request data and handle “stale” or “offline” in the UI if we want to show that. Controllers would stay the same; the change would be in the data/service layer (e.g. `DealsRepositoryImpl` or a new `CachedDealsDataSource` that the repository uses).
