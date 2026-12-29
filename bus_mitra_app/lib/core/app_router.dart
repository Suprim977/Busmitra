import 'package:go_router/go_router.dart';

import '../features/auth/app_user.dart';
import '../features/auth/auth_provider.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/home/driver_home_screen.dart';
import '../features/home/passenger_home_screen.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const passengerHome = '/passenger';
  static const driverHome = '/driver';
}

GoRouter createRouter(AuthProvider auth) => GoRouter(
  // Runs redirect again whenever the login state changes.
  refreshListenable: auth,
  redirect: (_, state) => _redirect(auth, state.matchedLocation),
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
    GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
    GoRoute(
      path: AppRoutes.register,
      builder: (_, _) => const RegisterScreen(),
    ),
    GoRoute(
      path: AppRoutes.passengerHome,
      builder: (_, _) => const PassengerHomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.driverHome,
      builder: (_, _) => const DriverHomeScreen(),
    ),
  ],
);

/// Returns where to send the user, or null to stay on [location].
String? _redirect(AuthProvider auth, String location) {
  const publicRoutes = {AppRoutes.login, AppRoutes.register};
  final isDriver = auth.user?.role == UserRole.driver;

  final target = switch (auth.status) {
    AuthStatus.loading || AuthStatus.unavailable => AppRoutes.splash,
    AuthStatus.signedOut =>
      publicRoutes.contains(location) ? location : AppRoutes.login,
    AuthStatus.signedIn =>
      isDriver ? AppRoutes.driverHome : AppRoutes.passengerHome,
  };
  return target == location ? null : target;
}
