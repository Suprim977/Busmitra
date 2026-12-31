import 'package:bus_mitra/core/api_client.dart';
import 'package:bus_mitra/features/search/recommendation_model.dart';
import 'package:bus_mitra/features/transport/transport_models.dart';
import 'package:bus_mitra/features/transport/transport_repository.dart';

/// Returns one stop near Koteshwor without using the network.
class FakeTransportRepository implements TransportRepository {
  ApiException? error;

  @override
  Future<List<BusStop>> getNearbyStops({
    required double lat,
    required double lng,
    required int radiusM,
  }) async {
    if (error case final error?) throw error;
    return const [
      BusStop(
        id: '1',
        name: 'Koteshwor',
        lat: 27.6800,
        lng: 85.3490,
        isVerified: false,
      ),
    ];
  }

  @override
  Future<List<BusStop>> getStops() => throw UnimplementedError();
  @override
  Future<List<RouteModel>> getRoutes() => throw UnimplementedError();
  @override
  Future<RouteModel> getRoute(String id) => throw UnimplementedError();
  @override
  Future<List<Bus>> getBuses() => throw UnimplementedError();
  @override
  Future<List<RecommendationOption>> getRecommendations({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) =>
      throw UnimplementedError();
}
