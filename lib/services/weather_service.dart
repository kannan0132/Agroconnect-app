import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherForecastDay {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;
  final double rainMm;

  const WeatherForecastDay({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
    required this.rainMm,
  });
}

class WeatherData {
  final String locationName;
  final double temperatureC;
  final double windSpeedKmh;
  final int humidityPercent;
  final int weatherCode;
  final List<WeatherForecastDay> dailyForecast;

  const WeatherData({
    required this.locationName,
    required this.temperatureC,
    required this.windSpeedKmh,
    required this.humidityPercent,
    required this.weatherCode,
    required this.dailyForecast,
  });

  String get conditionLabel => WeatherService.describeWeatherCode(weatherCode);

  String get farmingAdvisory {
    if (weatherCode >= 61 && weatherCode <= 99) {
      return 'Rain expected: Pause pesticide spraying and ensure field drainage.';
    }
    if (temperatureC >= 35) {
      return 'High heat: Irrigate early morning or evening to minimize evaporation.';
    }
    if (windSpeedKmh >= 25) {
      return 'Windy conditions: Avoid foliar spraying to prevent drift.';
    }
    return 'Favorable weather for field inspection, weeding, and fertilizer application.';
  }
}

class WeatherService {
  Future<WeatherData> fetchWeatherByCity(String city) async {
    final geoUri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': city,
      'count': '1',
      'language': 'en',
      'format': 'json',
    });

    final geoResp = await http.get(geoUri).timeout(const Duration(seconds: 12));
    if (geoResp.statusCode != 200) {
      throw Exception('Failed to look up city "$city"');
    }

    final geoJson = jsonDecode(geoResp.body) as Map<String, dynamic>;
    final results = geoJson['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) {
      throw Exception('Location "$city" not found');
    }

    final first = results.first as Map<String, dynamic>;
    final lat = (first['latitude'] as num).toDouble();
    final lon = (first['longitude'] as num).toDouble();
    final name = '${first['name']}, ${first['admin1'] ?? first['country'] ?? ''}';

    return fetchWeatherByCoords(lat, lon, locationLabel: name);
  }

  Future<WeatherData> fetchWeatherByCoords(
    double lat,
    double lon, {
    String locationLabel = 'Current Location',
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toString(),
      'longitude': lon.toString(),
      'current': 'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum',
      'timezone': 'auto',
      'forecast_days': '5',
    });

    final resp = await http.get(uri).timeout(const Duration(seconds: 12));
    if (resp.statusCode != 200) {
      throw Exception('Weather API error (${resp.statusCode})');
    }

    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final current = data['current'] as Map<String, dynamic>;
    final daily = data['daily'] as Map<String, dynamic>;

    final dates = List<String>.from(daily['time'] as List);
    final maxTemps = List<num>.from(daily['temperature_2m_max'] as List);
    final minTemps = List<num>.from(daily['temperature_2m_min'] as List);
    final codes = List<num>.from(daily['weather_code'] as List);
    final rains = List<num>.from(daily['precipitation_sum'] as List);

    final forecast = <WeatherForecastDay>[];
    for (var i = 0; i < dates.length; i++) {
      forecast.add(
        WeatherForecastDay(
          date: DateTime.parse(dates[i]),
          maxTemp: maxTemps[i].toDouble(),
          minTemp: minTemps[i].toDouble(),
          weatherCode: codes[i].toInt(),
          rainMm: rains[i].toDouble(),
        ),
      );
    }

    return WeatherData(
      locationName: locationLabel,
      temperatureC: (current['temperature_2m'] as num).toDouble(),
      windSpeedKmh: (current['wind_speed_10m'] as num).toDouble(),
      humidityPercent: (current['relative_humidity_2m'] as num).toInt(),
      weatherCode: (current['weather_code'] as num).toInt(),
      dailyForecast: forecast,
    );
  }

  static String describeWeatherCode(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 48) return 'Fog / Mist';
    if (code <= 57) return 'Light Drizzle';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow / Hail';
    if (code <= 82) return 'Rain Showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Fair';
  }
}
