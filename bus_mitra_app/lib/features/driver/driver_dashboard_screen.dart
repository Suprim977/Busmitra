import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import 'driver_models.dart';
import 'driver_repository.dart';

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  AssignedBus? _bus;
  ActiveTrip? _activeTrip;
  bool _loading = true;
  String? _error;

  Position? _lastPosition;
  StreamSubscription<Position>? _positionStream;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _stopGps();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = context.read<DriverRepository>();
      final result = await repo.getAssignedBus();
      if (!mounted) return;
      setState(() {
        _bus = result.bus;
        _activeTrip = result.activeTrip;
        _loading = false;
      });
      if (_activeTrip != null) _startGps();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _startTrip() async {
    final repo = context.read<DriverRepository>();
    final confirmed = await _confirm('Start a new trip?');
    if (!confirmed) return;

    try {
      final trip = await repo.startTrip();
      if (!mounted) return;
      setState(() => _activeTrip = trip);
      _startGps();
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    }
  }

  Future<void> _endTrip() async {
    final repo = context.read<DriverRepository>();
    final confirmed = await _confirm('End the current trip?');
    if (!confirmed) return;

    try {
      await repo.endTrip();
      _stopGps();
      if (!mounted) return;
      setState(() {
        _activeTrip = null;
        _lastPosition = null;
      });
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    }
  }

  void _startGps() {
    _positionStream?.cancel();
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen(
      (position) {
        if (mounted) setState(() => _lastPosition = position);
      },
      onError: (_) {},
    );
  }

  void _stopGps() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  Future<bool> _confirm(String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Confirm'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final bus = _bus;
    if (bus == null) return const SizedBox.shrink();

    final hasTrip = _activeTrip != null;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bus: ${bus.busNumber}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (bus.capacity != null) Text('Capacity: ${bus.capacity}'),
                Text('Status: ${bus.status}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (hasTrip) _gpsCard(),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: hasTrip ? null : _startTrip,
          child: const Text('Start Trip'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: hasTrip ? _endTrip : null,
          child: const Text('End Trip'),
        ),
      ],
    );
  }

  Widget _gpsCard() {
    final pos = _lastPosition;
    final accuracy = pos?.accuracy;
    final poor = accuracy != null && accuracy > 50;

    return Card(
      color: poor
          ? Theme.of(context).colorScheme.errorContainer
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'GPS Status',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (pos == null)
              const Text('Acquiring location…')
            else ...[
              Text('Accuracy: ${accuracy!.toStringAsFixed(1)} m'),
              if (poor)
                const Text(
                  'Warning: accuracy is worse than 50 m',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
