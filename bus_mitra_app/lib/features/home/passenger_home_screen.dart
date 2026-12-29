import 'package:flutter/material.dart';

import 'home_scaffold.dart';

class PassengerHomeScreen extends StatelessWidget {
  const PassengerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const HomeScaffold(
    title: 'BusMitra',
    message: 'The map and nearby stops will appear here.',
  );
}
