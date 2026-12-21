/// All fixed values of the app live here.
///
/// DummyJSON is a free fake REST API: it needs NO key and NO login, so there is
/// no secret anywhere in this project.
class ApiConstants {
  ApiConstants._();

  /// BaseOptions in the service adds this to every request path.
  static const String baseUrl = 'https://dummyjson.com';

  /// How many recipes we ask for in one page (the `limit` parameter).
  static const int pageSize = 10;
}

/// Keys used by shared_preferences, so we never repeat a raw string.
class PrefKeys {
  PrefKeys._();

  static const String isLoggedIn = 'is_logged_in';
  static const String username = 'username';
  static const String favorites = 'favorites';
  static const String themeMode = 'theme_mode';
}

/// Route paths used by go_router. Keeping them in one place avoids typos.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/home';
  static const String recipeDetails = '/recipe/:id';
  static const String favorites = '/favorites';
  static const String search = '/search';
  static const String addRecipe = '/add-recipe';

  /// Builds the real path for one recipe: /recipe/12
  static String recipeDetailsPath(int id) => '/recipe/$id';
}
