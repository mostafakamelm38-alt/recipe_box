import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';

/// The SharedPreferences instance is created once in main() and injected here
/// with an override, so every provider can use it synchronously.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

/// Immutable state of the auth feature.
class AuthState {
  const AuthState({
    this.isReady = false,
    this.isLoggedIn = false,
    this.username = '',
  });

  /// false until we have read the saved session from disk.
  final bool isReady;
  final bool isLoggedIn;
  final String username;

  AuthState copyWith({
    bool? isReady,
    bool? isLoggedIn,
    String? username,
  }) {
    return AuthState(
      isReady: isReady ?? this.isReady,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      username: username ?? this.username,
    );
  }
}

/// Holds the login state and writes it to shared_preferences.
class AuthNotifier extends StateNotifier<AuthState> {
  // The saved session is read in the initializer, so the very first state is
  // already correct and we never change state while the app is building.
  AuthNotifier(this._prefs) : super(_readSession(_prefs));

  final SharedPreferences _prefs;

  static AuthState _readSession(SharedPreferences prefs) {
    return AuthState(
      isReady: true,
      isLoggedIn: prefs.getBool(PrefKeys.isLoggedIn) ?? false,
      username: prefs.getString(PrefKeys.username) ?? '',
    );
  }

  /// The "login" is local only: we save the name and a flag.
  Future<void> login(String username) async {
    final String clean = username.trim();
    await _prefs.setBool(PrefKeys.isLoggedIn, true);
    await _prefs.setString(PrefKeys.username, clean);
    state = state.copyWith(isLoggedIn: true, username: clean);
  }

  Future<void> logout() async {
    await _prefs.setBool(PrefKeys.isLoggedIn, false);
    state = state.copyWith(isLoggedIn: false, username: '');
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(sharedPreferencesProvider));
});
