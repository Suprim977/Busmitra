import '../../core/api_client.dart';
import 'app_user.dart';

/// Calls the backend's /auth endpoints.
class AuthService {
  AuthService(this._api);

  final ApiClient _api;

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) => _api.post('/auth/register', {
    'fullName': fullName,
    'email': email,
    'password': password,
    'phone': ?phone,
  });

  Future<({String token, AppUser user})> login(
    String email,
    String password,
  ) async {
    final data = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    });
    return (
      token: data['token'] as String,
      user: AppUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<AppUser> me() async {
    final data = await _api.get('/auth/me');
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }
}
