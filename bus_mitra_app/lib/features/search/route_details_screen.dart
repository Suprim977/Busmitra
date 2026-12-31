import 'package:flutter/material.dart';

import 'recommendation_model.dart';

class RouteDetailsScreen extends StatelessWidget {
  const RouteDetailsScreen({super.key, required this.option});

  final RecommendationOption option;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Route Details')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _info('Type', option.type == 'direct' ? 'Direct' : 'Transfer'),
          _info('Total travel time', option.totalMinutes),
          _info('Walking distance', '${option.walkingDistanceM} m'),
          _info('Transfers', '${option.transfers}'),
          const Divider(height: 32),
          Text('Steps', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          for (var i = 0; i < option.steps.length; i++) ...[
            _stepCard(context, i, option.steps[i]),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _info(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
            Expanded(child: Text(value)),
          ],
        ),
      );

  Widget _stepCard(BuildContext context, int index, RecommendationStep step) {
    final minutes = (step.travelTimeSec / 60).ceil();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step ${index + 1}: Route ${step.routeCode}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text('Board at: ${step.boardStop}'),
            Text('Alight at: ${step.alightStop}'),
            Text('Ride time: $minutes min'),
          ],
        ),
      ),
    );
  }
}
