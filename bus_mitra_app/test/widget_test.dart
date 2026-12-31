import 'package:bus_mitra/core/api_client.dart';
import 'package:bus_mitra/features/auth/app_user.dart';
import 'package:bus_mitra/features/auth/auth_provider.dart';
import 'package:bus_mitra/features/auth/auth_service.dart';
import 'package:bus_mitra/features/auth/token_storage.dart';
import 'package:bus_mitra/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_driver_repository.dart';
import 'fake_transport_repository.dart';

class FakeStorage implements TokenStorage {
  FakeStorage([this.token]);
  String? token;

  @override
  Future<String?> read() async => token;
  @override
  Future<void> save(String value) async => token = value;
  @override
  Future<void> delete() async => token = null;
}

class FakeAuthService implements AuthService {
  FakeAuthService({this.role = UserRole.passenger, this.error});
  final UserRole role;
  ApiException? error;

  AppUser get _user =>
      AppUser(id: '1', fullName: 'Asha', email: 'a@example.com', role: role);

  @override
  Future<AppUser> me() async => error == null ? _user : throw error!;

  @override
  Future<({String token, AppUser user})> login(String e, String p) async =>
      error == null ? (token: 'new-token', user: _user) : throw error!;

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    if (error != null) throw error!;
  }
}

Future<void> startApp(
  WidgetTester tester,
  FakeAuthService service,
  FakeStorage storage,
) async {
  final auth = AuthProvider(
    api: ApiClient(),
    service: service,
    storage: storage,
  );
  await tester.pumpWidget(
    BusMitraApp(auth: auth, transport: FakeTransportRepository(), driver: FakeDriverRepository()),
  );
  await auth.restoreSession();
  await tester.pumpAndSettle();
}

Future<void> submitLogin(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'a@example.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'password123');
  await tester.tap(find.text('Log in'));
  await tester.pumpAndSettle();
}

void main() {
  // Tests have no location plugin, so act as if location is turned off.
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter.baseflow.com/geolocator'),
          (call) async => false,
        );
  });

  testWidgets('logs in, saves the token, then logs out', (tester) async {
    final storage = FakeStorage();
    await startApp(tester, FakeAuthService(), storage);
    expect(find.text('Log in to BusMitra'), findsOneWidget);

    await submitLogin(tester);
    expect(find.text('Namaste, Asha'), findsOneWidget);
    expect(storage.token, 'new-token');

    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log in to BusMitra'), findsOneWidget);
    expect(storage.token, isNull);
  });

  testWidgets('shows the server message when login fails', (tester) async {
    const error = ApiException('Invalid email or password', statusCode: 401);
    await startApp(tester, FakeAuthService(error: error), FakeStorage());
    await submitLogin(tester);
    expect(find.text('Invalid email or password'), findsOneWidget);
  });

  testWidgets('register rejects a short password', (tester) async {
    await startApp(tester, FakeAuthService(), FakeStorage());
    await tester.tap(find.text('New passenger? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(3), 'short');
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 characters'), findsOneWidget);
  });

  testWidgets('a saved driver login opens the driver home', (tester) async {
    await startApp(
      tester,
      FakeAuthService(role: UserRole.driver),
      FakeStorage('saved'),
    );
    expect(find.text('BusMitra Driver'), findsOneWidget);
  });

  testWidgets('an expired token returns to login', (tester) async {
    const error = ApiException('expired', statusCode: 401);
    final storage = FakeStorage('old');
    await startApp(tester, FakeAuthService(error: error), storage);
    expect(find.text('Log in to BusMitra'), findsOneWidget);
    expect(storage.token, isNull);
  });

  testWidgets('keeps the token when offline and can retry', (tester) async {
    final service = FakeAuthService(error: const ApiException('offline'));
    final storage = FakeStorage('saved');
    await startApp(tester, service, storage);
    expect(storage.token, 'saved');

    service.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Namaste, Asha'), findsOneWidget);
  });
}
