import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_provider.dart';

/// The app bar, greeting and logout button shared by both home screens.
class HomeScaffold extends StatelessWidget {
  const HomeScaffold({
    super.key,
    required this.title,
    required this.message,
    this.actions,
    this.child,
  });

  final String title;
  final String message;

  /// Extra actions shown in the app bar before the logout button.
  final List<Widget>? actions;

  /// Fills the space below the greeting.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          ...?actions,
          IconButton(
            onPressed: auth.logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Namaste, ${auth.user?.fullName ?? ''}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(message),
              ],
            ),
          ),
          if (child case final child?) Expanded(child: child),
        ],
      ),
    );
  }
}
