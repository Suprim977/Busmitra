class AssignedBus {
  const AssignedBus({
    required this.id,
    required this.busNumber,
    required this.status,
    this.capacity,
    this.defaultRouteId,
  });

  factory AssignedBus.fromJson(Map<String, dynamic> json) => AssignedBus(
    id: json['id'] as String,
    busNumber: json['busNumber'] as String,
    status: json['status'] as String,
    capacity: json['capacity'] as int?,
    defaultRouteId: json['defaultRouteId'] is Map
        ? (json['defaultRouteId'] as Map<String, dynamic>)['_id'] as String?
        : json['defaultRouteId'] as String?,
  );

  final String id;
  final String busNumber;
  final String status;
  final int? capacity;
  final String? defaultRouteId;
}

class ActiveTrip {
  const ActiveTrip({
    required this.id,
    required this.busId,
    required this.routeId,
    required this.status,
    required this.startedAt,
    this.endedAt,
  });

  factory ActiveTrip.fromJson(Map<String, dynamic> json) => ActiveTrip(
    id: json['id'] as String,
    busId: json['busId'] as String,
    routeId: json['routeId'] as String,
    status: json['status'] as String,
    startedAt: DateTime.parse(json['startedAt'] as String),
    endedAt: json['endedAt'] != null
        ? DateTime.parse(json['endedAt'] as String)
        : null,
  );

  final String id;
  final String busId;
  final String routeId;
  final String status;
  final DateTime startedAt;
  final DateTime? endedAt;
}
