import 'package:flutter/material.dart';

import 'recommendation_model.dart';
import 'route_details_screen.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.destination,
    required this.options,
  });

  final String destination;
  final List<RecommendationOption> options;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: options.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No routes found near your origin and destination.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: options.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final opt = options[index];
                return ListTile(
                  leading: Icon(
                    opt.type == 'direct'
                        ? Icons.directions_bus
                        : Icons.swap_horiz,
                  ),
                  title: Text(
                    '${opt.totalMinutes}  •  ${opt.walkingDistanceM} m walk',
                  ),
                  subtitle: Text(
                    '${opt.type == "direct" ? "Direct" : "1 transfer"}  •  ${opt.steps.map((s) => s.routeCode).join(" → ")}',
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RouteDetailsScreen(option: opt),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
