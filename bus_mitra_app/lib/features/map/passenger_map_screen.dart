import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../transport/transport_models.dart';
import '../transport/transport_repository.dart';
import 'location_service.dart';

/// Map of the bus stops around the passenger, or around Ratnapark if their
/// location is unknown.
class PassengerMapScreen extends StatefulWidget {
  const PassengerMapScreen({
    super.key,
    this.locationService = const LocationService(),
  });

  final LocationService locationService;

  @override
  State<PassengerMapScreen> createState() => _PassengerMapScreenState();
}

class _PassengerMapScreenState extends State<PassengerMapScreen> {
  static const _ratnapark = LatLng(27.7050, 85.3150);
  static const _zoom = 15.0;
  static const _nearbyRadiusM = 800;

  final _mapController = MapController();
  LatLng? _userLocation;
  bool _isLocating = true;
  String? _locationError;

  List<BusStop> _stops = const [];
  bool _isLoadingStops = false;
  String? _stopsMessage;

  bool get _isBusy => _isLocating || _isLoadingStops;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// Reads the location again, centres the map on it, and loads nearby stops.
  Future<void> _locateUser() async {
    setState(() {
      _isLocating = true;
      _locationError = null;
    });

    LatLng? location;
    String? error;
    try {
      final position = await widget.locationService.getCurrentPosition();
      location = LatLng(position.latitude, position.longitude);
    } on LocationException catch (e) {
      error = e.message;
    }

    // The user may have logged out while we were waiting.
    if (!mounted) return;
    setState(() {
      _isLocating = false;
      _locationError = error;
      _userLocation = location ?? _userLocation;
    });
    if (location != null) _mapController.move(location, _zoom);
    await _loadStops();
  }

  Future<void> _loadStops() async {
    setState(() {
      _isLoadingStops = true;
      _stopsMessage = null;
    });

    final center = _userLocation ?? _ratnapark;
    var stops = const <BusStop>[];
    String? message;
    try {
      stops = await context.read<TransportRepository>().getNearbyStops(
        lat: center.latitude,
        lng: center.longitude,
        radiusM: _nearbyRadiusM,
      );
      if (stops.isEmpty) {
        message = 'No bus stops within $_nearbyRadiusM m.';
      }
    } on ApiException catch (e) {
      message = 'Could not load bus stops. ${e.message}';
    } catch (e) {
      debugPrint('Could not read the bus stops: $e');
      message = 'Could not load bus stops.';
    }

    if (!mounted) return;
    setState(() {
      _isLoadingStops = false;
      _stops = stops;
      _stopsMessage = message;
    });
  }

  void _showStop(BusStop stop) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.directions_bus),
          title: Text(stop.name),
          subtitle: stop.isVerified
              ? null
              : const Text('Approximate position, not yet verified'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Keeps the controls above the phone's navigation bar.
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _ratnapark,
            initialZoom: _zoom,
            onMapReady: _locateUser,
            // Keep north at the top.
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.yourname.bus_mitra',
            ),
            MarkerLayer(
              markers: [
                for (final stop in _stops)
                  Marker(
                    point: LatLng(stop.lat, stop.lng),
                    width: 48,
                    height: 48,
                    child: IconButton(
                      onPressed: () => _showStop(stop),
                      tooltip: stop.name,
                      icon: const Icon(Icons.directions_bus),
                      color: colors.error,
                    ),
                  ),
              ],
            ),
            if (_userLocation case final location?)
              MarkerLayer(
                markers: [
                  Marker(
                    point: location,
                    child: Icon(
                      Icons.my_location,
                      color: colors.primary,
                      semanticLabel: 'Your location',
                    ),
                  ),
                ],
              ),
          ],
        ),
        // OpenStreetMap's licence requires this credit to stay visible.
        Positioned(
          left: 0,
          bottom: bottomInset,
          child: Container(
            color: Colors.white70,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: const Text(
              '© OpenStreetMap contributors',
              style: TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: bottomInset + 32,
          child: FloatingActionButton(
            onPressed: _isBusy ? null : _locateUser,
            tooltip: 'Go to my location',
            child: const Icon(Icons.gps_fixed),
          ),
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Column(
            children: [
              if (_isLocating)
                const _LoadingCard('Finding your location...')
              else if (_locationError case final error?)
                _MessageCard(error, onRetry: _isBusy ? null : _locateUser),
              if (_isLoadingStops)
                const _LoadingCard('Loading nearby bus stops...')
              else if (_stopsMessage case final message?)
                _MessageCard(message, onRetry: _isBusy ? null : _loadStops),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

class _MessageCard extends StatelessWidget {
  const _MessageCard(this.message, {required this.onRetry});

  final String message;

  /// Null while a request is already running.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    ),
  );
}
