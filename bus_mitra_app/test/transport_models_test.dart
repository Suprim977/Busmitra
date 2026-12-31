import 'package:bus_mitra/features/transport/transport_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads a route with its stops', () {
    final route = RouteModel.fromJson({
      'id': 'r1',
      'code': 'R1-OUT',
      'name': 'Ratnapark to Koteshwor',
      'direction': 'outbound',
      'verificationStatus': 'unverified',
      'stops': [
        {
          'sequence': 1,
          'distanceFromStartM': 0,
          'travelTimeFromPrevSec': 0,
          'stop': {
            'id': 's1',
            'name': 'Ratnapark',
            // A whole number, which JSON sends as an int.
            'lat': 27,
            'lng': 85.315,
            'verificationStatus': 'verified',
          },
        },
      ],
    });
    expect(route.isVerified, isFalse);
    expect(route.stops.single.stop.name, 'Ratnapark');
    expect(route.stops.single.stop.lat, 27.0);
    expect(route.stops.single.stop.isVerified, isTrue);
  });

  test('reads a bus with missing optional values', () {
    final bus = Bus.fromJson({
      'id': 'b1',
      'busNumber': 'TEST-BUS-1',
      'status': 'outOfService',
      'capacity': null,
      'defaultRouteId': null,
    });
    expect(bus.isInService, isFalse);
    expect(bus.capacity, isNull);
  });
}
