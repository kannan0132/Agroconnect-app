import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../models/market_location.dart';
import '../../services/firestore_service.dart';
import '../../services/seed_data_service.dart';

class NearbyMarketsScreen extends StatefulWidget {
  const NearbyMarketsScreen({super.key});

  @override
  State<NearbyMarketsScreen> createState() => _NearbyMarketsScreenState();
}

class _NearbyMarketsScreenState extends State<NearbyMarketsScreen> {
  final _firestore = FirestoreService();
  GoogleMapController? _mapController;
  Position? _userPos;
  String _searchQuery = '';
  bool _showMap = true;

  @override
  void initState() {
    super.initState();
    _detectLocation();
  }

  Future<void> _detectLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition();
        if (mounted) {
          setState(() => _userPos = pos);
          _mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(
              LatLng(pos.latitude, pos.longitude),
              9.5,
            ),
          );
        }
      }
    } catch (_) {}
  }

  double? _distanceKm(MarketLocation market) {
    if (_userPos == null) return null;
    final meters = Geolocator.distanceBetween(
      _userPos!.latitude,
      _userPos!.longitude,
      market.latitude,
      market.longitude,
    );
    return meters / 1000.0;
  }

  Future<void> _openDirections(MarketLocation market) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${market.latitude},${market.longitude}',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Markets'),
        actions: [
          IconButton(
            icon: Icon(_showMap ? Icons.list_alt : Icons.map_outlined),
            tooltip: _showMap ? 'List View' : 'Map View',
            onPressed: () => setState(() => _showMap = !_showMap),
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'My Location',
            onPressed: _detectLocation,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search APMC mandi, district, or crop...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<MarketLocation>>(
              stream: _firestore.streamMarkets(),
              builder: (context, snapshot) {
                final raw = (snapshot.data == null || snapshot.data!.isEmpty)
                    ? SeedDataService.defaultMarkets
                    : snapshot.data!;

                final markets = raw.where((m) {
                  if (_searchQuery.isEmpty) return true;
                  return m.name.toLowerCase().contains(_searchQuery) ||
                      m.district.toLowerCase().contains(_searchQuery) ||
                      m.majorCrops
                          .any((c) => c.toLowerCase().contains(_searchQuery));
                }).toList();

                if (_userPos != null) {
                  markets.sort((a, b) =>
                      (_distanceKm(a) ?? 0).compareTo(_distanceKm(b) ?? 0));
                }

                final markers = markets
                    .map(
                      (m) => Marker(
                        markerId: MarkerId(m.id),
                        position: LatLng(m.latitude, m.longitude),
                        infoWindow: InfoWindow(
                          title: m.name,
                          snippet: '${m.district} • ${m.openHours}',
                        ),
                      ),
                    )
                    .toSet();

                final initialTarget = _userPos != null
                    ? LatLng(_userPos!.latitude, _userPos!.longitude)
                    : (markets.isNotEmpty
                        ? LatLng(markets.first.latitude, markets.first.longitude)
                        : const LatLng(12.9716, 77.5946));

                return Column(
                  children: [
                    if (_showMap && !kIsWeb)
                      SizedBox(
                        height: 250,
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: initialTarget,
                            zoom: 7.5,
                          ),
                          myLocationEnabled: _userPos != null,
                          markers: markers,
                          onMapCreated: (ctrl) => _mapController = ctrl,
                        ),
                      ),
                    if (_showMap && kIsWeb)
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.lightGreen,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.primaryGreen.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.map_rounded,
                              size: 36,
                              color: AppTheme.primaryGreen,
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nearby Markets Map',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Sorted by distance from your location. Tap Directions on any mandi below.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              onPressed: () {
                                if (markets.isNotEmpty) {
                                  _openDirections(markets.first);
                                }
                              },
                              icon: const Icon(Icons.open_in_new, size: 16),
                              label: const Text('Open Map'),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: markets.length,
                        itemBuilder: (context, index) {
                          final market = markets[index];
                          final dist = _distanceKm(market);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          market.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      if (dist != null)
                                        Chip(
                                          label: Text(
                                            '${dist.toStringAsFixed(1)} km',
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                          backgroundColor: AppTheme.lightGreen,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    market.address,
                                    style: const TextStyle(
                                      color: AppTheme.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Hours: ${market.openHours} • ${market.phone}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Crops: ${market.majorCrops.join(', ')}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.primaryGreen,
                                          ),
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: () =>
                                            _openDirections(market),
                                        icon: const Icon(Icons.directions,
                                            size: 18),
                                        label: const Text('Directions'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
