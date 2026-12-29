import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/app_router.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient();
  final auth = AuthProvider(api: api, service: AuthService(api));
  auth.restoreSession();
  runApp(BusMitraApp(auth: auth));
}

class BusMitraApp extends StatefulWidget {
  const BusMitraApp({super.key, required this.auth});

  final AuthProvider auth;

  @override
  State<BusMitraApp> createState() => _BusMitraAppState();
}

class _BusMitraAppState extends State<BusMitraApp> {
  // Created once, so rebuilding the app does not reset navigation.
  late final _router = createRouter(widget.auth);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.auth,
      child: MaterialApp.router(
        title: 'BusMitra',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        routerConfig: _router,
      ),
    );
  }
}
