import 'package:flutter/material.dart';

import 'home_scaffold.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const HomeScaffold(
    title: 'BusMitra Driver',
    message: 'Your assigned bus and trips will appear here.',
  );
}
