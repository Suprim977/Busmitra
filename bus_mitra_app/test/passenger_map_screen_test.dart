import 'package:bus_mitra/features/map/location_service.dart';
import 'package:bus_mitra/features/map/passenger_map_screen.dart';
import 'package:bus_mitra/core/api_client.dart';
import 'package:bus_mitra/features/transport/transport_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import 'fake_transport_repository.dart';

class FakeLocationService implements LocationService {
  String? error;

  @override
  Future<Position> getCurrentPosition() async {
    if (error case final message?) throw LocationException(message);
    return Position(
      latitude: 27.6780,
      longitude: 85.3490,
      timestamp: DateTime(2026),
      accuracy: 5,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

Future<void> pumpMap(
  WidgetTester tester,
  LocationService location,
  TransportRepository transport,
) async {
  await tester.pumpWidget(
    Provider.value(
      value: transport,
      child: MaterialApp(
        home: Scaffold(body: PassengerMapScreen(locationService: location)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows an error, then the marker after a retry', (tester) async {
    final service = FakeLocationService()..error = 'Location is turned off.';
    await pumpMap(tester, service, FakeTransportRepository());
    expect(find.text('Location is turned off.'), findsOneWidget);
    expect(find.byIcon(Icons.my_location), findsNothing);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);

    service.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Location is turned off.'), findsNothing);
    expect(find.byIcon(Icons.my_location), findsOneWidget);
  });

  testWidgets('tapping a stop marker shows its name', (tester) async {
    await pumpMap(tester, FakeLocationService(), FakeTransportRepository());
    await tester.tap(find.byTooltip('Koteshwor'));
    await tester.pumpAndSettle();
    expect(find.text('Koteshwor'), findsOneWidget);
    expect(find.textContaining('not yet verified'), findsOneWidget);
  });

  testWidgets('shows an error when stops fail to load, then retries', (
    tester,
  ) async {
    final transport = FakeTransportRepository()
      ..error = const ApiException('Server is down.');
    await pumpMap(tester, FakeLocationService(), transport);
    expect(find.textContaining('Server is down.'), findsOneWidget);

    transport.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Server is down.'), findsNothing);
    expect(find.byTooltip('Koteshwor'), findsOneWidget);
  });
}
