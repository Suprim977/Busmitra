/// Address of the BusMitra backend.
///
/// 10.0.2.2 is how the Android emulator reaches the computer it runs on.
/// For another device, pass a different address when starting the app:
/// flutter run --dart-define=API_BASE_URL=http://127.0.0.1:5000/api/v1
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:5000/api/v1',
);
