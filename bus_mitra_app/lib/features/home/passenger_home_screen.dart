import 'package:flutter/material.dart';

import '../map/passenger_map_screen.dart';
import 'home_scaffold.dart';

class PassengerHomeScreen extends StatelessWidget {
  const PassengerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const HomeScaffold(
    title: 'BusMitra',
    message: 'Here is the map around you.',
    child: PassengerMapScreen(),
  );
}
