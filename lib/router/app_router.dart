import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants.dart';
import '../models/recipe.dart';
import '../providers/auth_provider.dart';
import '../screens/add_recipe_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/recipe_details_screen.dart';
import '../screens/search_screen.dart';
import '../screens/splash_screen.dart';

/// The app router. It is a provider so the redirect can read the auth state.
final routerProvider = Provider<GoRouter>((ref) {
  // go_router re-runs `redirect` every time this notifier changes.
  final ValueNotifier<int> refresh = ValueNotifier<int>(0);
  ref.listen<AuthState>(authProvider, (AuthState? previous, AuthState next) {
    refresh.value++;
  });

  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,

    /// THE ROUTE GUARD.
    /// Runs before every navigation. Returning a path redirects there,
    /// returning null means "this navigation is allowed".
    redirect: (BuildContext context, GoRouterState state) {
      final AuthState auth = ref.read(authProvider);
      final String location = state.matchedLocation;
      final bool onSplash = location == AppRoutes.splash;
      final bool onLogin = location == AppRoutes.login;

      // 1) Session not read from disk yet -> stay on the splash screen.
      if (!auth.isReady) {
        return onSplash ? null : AppRoutes.splash;
      }
      // 2) Not logged in -> only the login screen is reachable.
      if (!auth.isLoggedIn) {
        return onLogin ? null : AppRoutes.login;
      }
      // 3) Logged in -> splash and login make no sense, go home.
      if (onLogin || onSplash) {
        return AppRoutes.home;
      }
      return null;
    },

    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (BuildContext context, GoRouterState state) =>
            const HomeScreen(),
      ),
      // Navigation WITH data: the id travels in the path, and the whole Recipe
      // travels in `extra` so the details screen does not need a request.
      GoRoute(
        path: AppRoutes.recipeDetails,
        name: 'recipeDetails',
        builder: (BuildContext context, GoRouterState state) {
          final int id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          final Object? extra = state.extra;
          return RecipeDetailsScreen(
            recipeId: id,
            initialRecipe: extra is Recipe ? extra : null,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.favorites,
        name: 'favorites',
        builder: (BuildContext context, GoRouterState state) =>
            const FavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.search,
        name: 'search',
        builder: (BuildContext context, GoRouterState state) =>
            const SearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.addRecipe,
        name: 'addRecipe',
        builder: (BuildContext context, GoRouterState state) =>
            const AddRecipeScreen(),
      ),
    ],

    errorBuilder: (BuildContext context, GoRouterState state) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('Page not found: ${state.uri}'),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      );
    },
  );

  ref.onDispose(() {
    refresh.dispose();
    router.dispose();
  });

  return router;
});
