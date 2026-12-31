import '../../core/api_client.dart';
import '../search/recommendation_model.dart';
import 'transport_models.dart';

/// Reads stops, routes and buses from the backend.
/// Every method throws [ApiException] if the request fails.
class TransportRepository {
  TransportRepository(this._api);

  final ApiClient _api;

  Future<List<BusStop>> getStops() =>
      _getList('/stops', 'stops', BusStop.fromJson);

  /// Stops within [radiusM] metres, closest first.
  Future<List<BusStop>> getNearbyStops({
    required double lat,
    required double lng,
    required int radiusM,
  }) => _getList(
    '/stops/nearby?lat=$lat&lng=$lng&radius=$radiusM',
    'stops',
    BusStop.fromJson,
  );

  Future<List<RouteModel>> getRoutes() =>
      _getList('/routes', 'routes', RouteModel.fromJson);

  Future<RouteModel> getRoute(String id) async {
    final data = await _api.get('/routes/$id');
    return RouteModel.fromJson(data['route'] as Map<String, dynamic>);
  }

  Future<List<Bus>> getBuses() => _getList('/buses', 'buses', Bus.fromJson);

  Future<List<RecommendationOption>> getRecommendations({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final data = await _api.post('/routes/recommend', {
      'origin': {'lat': originLat, 'lng': originLng},
      'destination': {'lat': destLat, 'lng': destLng},
    });
    return [
      for (final item in data['options'] as List)
        RecommendationOption.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<List<T>> _getList<T>(
    String path,
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final data = await _api.get(path);
    return [
      for (final item in data[key] as List)
        fromJson(item as Map<String, dynamic>),
    ];
  }
}
