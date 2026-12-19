import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _weatherService = WeatherService();
  final _cityCtrl = TextEditingController();
  WeatherData? _weather;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final district = context.read<AppAuthProvider>().profile?.district;
    final initialCity =
        (district != null && district.isNotEmpty) ? district : 'Bengaluru';
    _cityCtrl.text = initialCity;
    _loadByCity(initialCity);
  }

  @override
  void dispose() {
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadByCity(String city) async {
    if (city.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _weatherService.fetchWeatherByCity(city.trim());
      if (mounted) setState(() => _weather = data);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadByGps() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        throw Exception('Location permission denied.');
      }
      final pos = await Geolocator.getCurrentPosition();
      final data = await _weatherService.fetchWeatherByCoords(
        pos.latitude,
        pos.longitude,
        locationLabel: 'Your GPS Location',
      );
      if (mounted) setState(() => _weather = data);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather Forecast')),
      body: RefreshIndicator(
        onRefresh: () => _loadByCity(_cityCtrl.text),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Enter district or city...',
                      prefixIcon: Icon(Icons.location_city),
                    ),
                    onSubmitted: _loadByCity,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _loadByCity(_cityCtrl.text),
                  icon: const Icon(Icons.search),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  onPressed: _loadByGps,
                  tooltip: 'Use GPS',
                  icon: const Icon(Icons.my_location),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red.shade800),
                  ),
                ),
              )
            else if (_weather != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _weather!.locationName,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_weather!.temperatureC.toStringAsFixed(1)}°C',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _weather!.conditionLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Humidity: ${_weather!.humidityPercent}%  •  Wind: ${_weather!.windSpeedKmh} km/h',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                color: AppTheme.lightGreen,
                child: ListTile(
                  leading: const Icon(
                    Icons.tips_and_updates,
                    color: AppTheme.primaryGreen,
                  ),
                  title: const Text(
                    'Farming Advisory',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(_weather!.farmingAdvisory),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '5-Day Forecast',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ..._weather!.dailyForecast.map(
                (day) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(
                      Icons.wb_sunny_outlined,
                      color: AppTheme.harvestAmber,
                    ),
                    title: Text(DateFormat('EEE, dd MMM').format(day.date)),
                    subtitle: Text(
                      '${WeatherService.describeWeatherCode(day.weatherCode)} • Rain: ${day.rainMm.toStringAsFixed(1)} mm',
                    ),
                    trailing: Text(
                      '${day.maxTemp.toStringAsFixed(0)}° / ${day.minTemp.toStringAsFixed(0)}°C',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
