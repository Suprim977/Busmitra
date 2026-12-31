import 'package:flutter/material.dart';

import '../map/passenger_map_screen.dart';
import '../search/search_screen.dart';
import 'home_scaffold.dart';

class PassengerHomeScreen extends StatelessWidget {
  const PassengerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => HomeScaffold(
    title: 'BusMitra',
    message: 'Here is the map around you.',
    actions: [
      IconButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
        ),
        icon: const Icon(Icons.search),
        tooltip: 'Search route',
      ),
    ],
    child: const PassengerMapScreen(),
  );
}
