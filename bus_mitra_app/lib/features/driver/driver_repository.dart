import '../../core/api_client.dart';
import 'driver_models.dart';

class DriverRepository {
  DriverRepository(this._api);

  final ApiClient _api;

  Future<({AssignedBus bus, ActiveTrip? activeTrip})> getAssignedBus() async {
    final data = await _api.get('/driver/assigned-bus');
    final bus = AssignedBus.fromJson(data['bus'] as Map<String, dynamic>);
    final tripJson = data['activeTrip'];
    final activeTrip = tripJson != null
        ? ActiveTrip.fromJson(tripJson as Map<String, dynamic>)
        : null;
    return (bus: bus, activeTrip: activeTrip);
  }

  Future<ActiveTrip> startTrip() async {
    final data = await _api.post('/driver/trips/start', {});
    return ActiveTrip.fromJson(data['trip'] as Map<String, dynamic>);
  }

  Future<ActiveTrip> endTrip() async {
    final data = await _api.post('/driver/trips/end', {});
    return ActiveTrip.fromJson(data['trip'] as Map<String, dynamic>);
  }
}
