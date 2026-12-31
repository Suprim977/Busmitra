import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../transport/transport_repository.dart';
import 'results_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  String? _error;

  // Nominatim result cache.
  static final Map<String, List<_Place>> _cache = {};

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final repo = context.read<TransportRepository>();

    try {
      final places = await _geocode(query);
      if (places.isEmpty) {
        setState(() => _error = 'No places found for "$query".');
        return;
      }
      final dest = places.first;

      final options = await repo.getRecommendations(
        originLat: 27.705,
        originLng: 85.315,
        destLat: dest.lat,
        destLng: dest.lng,
      );

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResultsScreen(
            destination: dest.name,
            options: options,
          ),
        ),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<List<_Place>> _geocode(String query) async {
    if (_cache.containsKey(query)) return _cache[query]!;

    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/search?format=json&q=${Uri.encodeComponent(query)}',
    );
    final response = await http.get(
      uri,
      headers: {'User-Agent': 'BusMitra/1.0 (student project)'},
    );
    if (response.statusCode != 200) {
      throw Exception('Geocoding failed (${response.statusCode}).');
    }
    final list = jsonDecode(response.body) as List;
    final places = [
      for (final item in list)
        _Place(
          name: (item as Map<String, dynamic>)['display_name'] as String,
          lat: double.parse(item['lat'] as String),
          lng: double.parse(item['lon'] as String),
        ),
    ];
    _cache[query] = places;
    return places;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Route')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Destination',
                hintText: 'e.g. Koteshwor',
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loading ? null : _search,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: const Text('Search'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Place {
  const _Place({required this.name, required this.lat, required this.lng});
  final String name;
  final double lat;
  final double lng;
}
