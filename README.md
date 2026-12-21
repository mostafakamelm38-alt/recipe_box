# Recipe Box

A small Flutter app that browses recipes from the free [DummyJSON](https://dummyjson.com/)
API. It was built as the final project for the Flutter course: it uses
`go_router` with a redirect guard, a `dio` service layer, models with
`fromJson`/`toJson`, the three screen states (loading / error / data),
pagination, search, a details screen, favorites saved on the device, a light
and a dark theme, and two validated forms.

No API key, no login server, no secrets: DummyJSON is a free fake REST API.

## What the app does

| Screen | What it shows |
| --- | --- |
| Splash | The logo while the saved session is read from the device. |
| Login | A validated form (name + password). The session is stored on the device only. |
| Home | A list of recipes, tag filter chips, infinite scroll, pull to refresh, favorite button on every row. |
| Search | A validated form with a debounced search field, a results list and an empty state. |
| Details | One recipe: image, rating, time, servings, calories, tags, ingredients, instructions. |
| Favorites | The recipes saved on the device, with a delete button. |
| Add recipe | A validated form that POSTs a new recipe to `/recipes/add` and shows the answer. |

## API endpoints used

All of them are in `lib/services/recipe_service.dart`:

| Method in the app | Request |
| --- | --- |
| `fetchRecipes(limit, skip)` | `GET /recipes?limit=10&skip=0` |
| `searchRecipes(query)` | `GET /recipes/search?q=pizza&limit=20` |
| `fetchRecipesByTag(tag)` | `GET /recipes/tag/Main%20course?limit=10&skip=0` |
| `fetchRecipeById(id)` | `GET /recipes/{id}` |
| `fetchTags()` | `GET /recipes/tags` |
| `addRecipe(body)` | `POST /recipes/add` |

`/recipes/add` only simulates the call: DummyJSON does not store anything, it
answers with the recipe you sent plus a new id. The app says that in the dialog
it shows after a successful submit.

## Project structure

```
lib/
  main.dart                  runApp + ProviderScope override for SharedPreferences
  core/
    constants.dart           base URL, page size, SharedPreferences keys, route paths
    app_exception.dart       the error type the UI understands
    app_theme.dart           light and dark ThemeData from one seed colour
  models/
    recipe.dart              Recipe + fromJson + toJson
    recipe_page.dart         one page of recipes (recipes, total, skip, limit)
  services/
    recipe_service.dart      every HTTP call, and DioException -> AppException
  providers/
    auth_provider.dart       session (isReady, isLoggedIn, username)
    theme_provider.dart      ThemeMode, saved on the device
    favorites_provider.dart  the favorites list, saved as JSON strings
    recipes_provider.dart    home list: recipes, tags, pagination flags
    search_provider.dart     search state + debounce
  router/
    app_router.dart          GoRouter + the redirect guard
  screens/                   splash, login, home, search, details, favorites, add
  widgets/                   recipe_card, recipe_image, tag_filter_bar, state_views
```

## Packages and why

| Package | Why it is here |
| --- | --- |
| `flutter_riverpod` | State management: the state lives outside the widgets, so it survives navigation and is easy to test. |
| `go_router` | Declarative routes with a `redirect` guard and a path parameter (`/recipe/:id`). |
| `dio` | HTTP client with `BaseOptions` (base URL, timeouts) and a typed `DioException`. |
| `shared_preferences` | Small local storage: session flag, favorites, theme mode. |

## State management: why Riverpod, and how the state flows

Every piece of state has one owner, and the widgets only read it:

```
Widget (ref.watch)  ->  Provider / StateNotifierProvider  ->  Notifier  ->  RecipeService  ->  DummyJSON
        ^                                                                     |
        +----------------------------- new state <---------------------------+
```

* `ref.watch(provider)` inside `build` reads the state and rebuilds the widget
  when it changes.
* `ref.read(provider.notifier).someAction()` inside a callback (a button, a
  scroll listener) sends an intent; the notifier does the work and publishes a
  new immutable state.
* `Provider` is used for things that never change (the `RecipeService`, the
  `SharedPreferences` instance). `StateNotifierProvider` is used for state that
  changes over time.

Why Riverpod instead of `setState`: the favorites list, the session and the
theme are needed by more than one screen. With `setState` that state would have
to be lifted into the widget tree and passed down by hand; with Riverpod every
screen asks for exactly the piece it needs, and only that piece is rebuilt
(`select` is used on the cards so a card rebuilds only when its own favorite
state changes).

## How to run

```bash
# 1) one time only, if the android/ and web/ folders are missing:
flutter create .

# 2) install the packages
flutter pub get

# 3) run (Chrome, an emulator, or a phone)
flutter run -d chrome
flutter run            # picks the connected device
```

The first run shows the splash screen, then the login screen. Any name of 3+
characters and any password of 6+ characters work: the login is local and is
only there to demonstrate the route guard.

## How to build the APK

```bash
flutter build apk --release
```

The file is written to `build/app/outputs/flutter-apk/app-release.apk`.
The default Flutter template signs the release build with the debug key, which
is fine for a course submission. For a real store release you would create a
keystore and a `key.properties` file.

## Things worth knowing

* `flutter create .` only adds the platform folders (`android/`, `ios/`, `web/`)
  that match your installed Flutter version; it does not touch `lib/`.
* The tag filter calls `/recipes/tag/{tag}`, and the tag is URL encoded because
  some tags contain a space (`Main course`).
* Pagination uses `skip` and `limit`: `skip` is how many recipes are already
  loaded, and the list stops when the loaded count reaches `total`.
* Nothing in this project contains an API key or a password.
