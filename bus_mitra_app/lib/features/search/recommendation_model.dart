class RecommendationStep {
  const RecommendationStep({
    required this.routeCode,
    required this.boardStop,
    required this.alightStop,
    required this.travelTimeSec,
  });

  factory RecommendationStep.fromJson(Map<String, dynamic> json) =>
      RecommendationStep(
        routeCode: json['routeCode'] as String,
        boardStop: json['boardStop'] as String,
        alightStop: json['alightStop'] as String,
        travelTimeSec: (json['travelTimeSec'] as num).toInt(),
      );

  final String routeCode;
  final String boardStop;
  final String alightStop;
  final int travelTimeSec;
}

class RecommendationOption {
  const RecommendationOption({
    required this.type,
    required this.totalTravelTimeSec,
    required this.walkingDistanceM,
    required this.transfers,
    required this.steps,
  });

  factory RecommendationOption.fromJson(Map<String, dynamic> json) =>
      RecommendationOption(
        type: json['type'] as String,
        totalTravelTimeSec: (json['totalTravelTimeSec'] as num).toInt(),
        walkingDistanceM: (json['walkingDistanceM'] as num).toInt(),
        transfers: (json['transfers'] as num).toInt(),
        steps: [
          for (final s in json['steps'] as List)
            RecommendationStep.fromJson(s as Map<String, dynamic>),
        ],
      );

  final String type;
  final int totalTravelTimeSec;
  final int walkingDistanceM;
  final int transfers;
  final List<RecommendationStep> steps;

  String get totalMinutes => '${(totalTravelTimeSec / 60).ceil()} min';
}
