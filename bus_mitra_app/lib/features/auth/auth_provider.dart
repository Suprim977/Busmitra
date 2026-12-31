import 'package:flutter/foundation.dart';

import '../../core/api_client.dart';
import 'app_user.dart';
import 'auth_service.dart';
import 'token_storage.dart';

enum AuthStatus {
  /// Checking for a saved login.
  loading,

  /// A login is saved, but the server could not confirm it.
  unavailable,
  signedOut,
  signedIn,
}

/// Holds who is logged in. The router listens to it to choose the screen.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this._api,
    required this._service,
    this._storage = const TokenStorage(),
  }) {
    _api.onUnauthorized = logout;
  }

  final ApiClient _api;
  final AuthService _service;
  final TokenStorage _storage;

  AuthStatus _status = AuthStatus.loading;
  AuthStatus get status => _status;

  AppUser? _user;
  AppUser? get user => _user;

  /// Logs in again with the saved token, if there is one.
  Future<void> restoreSession() async {
    _setState(AuthStatus.loading);
    try {
      final token = await _storage.read();
      if (token == null) {
        _setState(AuthStatus.signedOut);
        return;
      }
      _api.token = token;
      _setState(AuthStatus.signedIn, await _service.me());
    } on ApiException catch (e) {
      // 401: token expired. 404: account deleted. Anything else may be
      // temporary, so keep the token and let the user retry.
      if (e.statusCode == 401 || e.statusCode == 404) {
        await logout();
      } else {
        _setState(AuthStatus.unavailable);
      }
    } catch (e) {
      debugPrint('Could not restore the saved login: $e');
      await logout();
    }
  }

  /// Throws [ApiException] if the login is rejected.
  Future<void> login(String email, String password) async {
    final result = await _service.login(email, password);
    await _storage.save(result.token);
    _api.token = result.token;
    _setState(AuthStatus.signedIn, result.user);
  }

  /// Creates a passenger account, then logs in to it.
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    await _service.register(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
    );
    await login(email, password);
  }

  /// Logging out only means forgetting the token on this phone.
  Future<void> logout() async {
    _api.token = null;
    _setState(AuthStatus.signedOut);
    try {
      await _storage.delete();
    } catch (e) {
      debugPrint('Could not delete the saved login: $e');
    }
  }

  void _setState(AuthStatus status, [AppUser? user]) {
    _status = status;
    _user = user;
    notifyListeners();
  }
}
