class BusStop {
  const BusStop({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.isVerified,
  });

  factory BusStop.fromJson(Map<String, dynamic> json) => BusStop(
    id: json['id'] as String,
    name: json['name'] as String,
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
    isVerified: json['verificationStatus'] == 'verified',
  );

  final String id;
  final String name;
  final double lat;
  final double lng;

  /// False until the position has been checked in the field.
  final bool isVerified;
}

/// A stop's place within one route.
class RouteStop {
  const RouteStop({
    required this.stop,
    required this.sequence,
    required this.distanceFromStartM,
    required this.travelTimeFromPrevSec,
  });

  factory RouteStop.fromJson(Map<String, dynamic> json) => RouteStop(
    stop: BusStop.fromJson(json['stop'] as Map<String, dynamic>),
    sequence: json['sequence'] as int,
    distanceFromStartM: (json['distanceFromStartM'] as num).toDouble(),
    travelTimeFromPrevSec: (json['travelTimeFromPrevSec'] as num).toDouble(),
  );

  final BusStop stop;
  final int sequence;
  final double distanceFromStartM;
  final double travelTimeFromPrevSec;
}

/// One direction of travel. The way back is a separate route.
class RouteModel {
  const RouteModel({
    required this.id,
    required this.code,
    required this.name,
    required this.direction,
    required this.isVerified,
    required this.stops,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) => RouteModel(
    id: json['id'] as String,
    code: json['code'] as String,
    name: json['name'] as String,
    direction: json['direction'] as String,
    isVerified: json['verificationStatus'] == 'verified',
    stops: [
      for (final stop in json['stops'] as List)
        RouteStop.fromJson(stop as Map<String, dynamic>),
    ],
  );

  final String id;
  final String code;
  final String name;
  final String direction;
  final bool isVerified;

  /// In travel order.
  final List<RouteStop> stops;
}

class Bus {
  const Bus({
    required this.id,
    required this.busNumber,
    required this.isInService,
    this.capacity,
    this.defaultRouteId,
  });

  factory Bus.fromJson(Map<String, dynamic> json) => Bus(
    id: json['id'] as String,
    busNumber: json['busNumber'] as String,
    isInService: json['status'] == 'inService',
    capacity: json['capacity'] as int?,
    defaultRouteId: json['defaultRouteId'] as String?,
  );

  final String id;
  final String busNumber;
  final bool isInService;
  final int? capacity;
  final String? defaultRouteId;
}
