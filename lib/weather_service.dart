import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // 🌍 OpenWeather API configuration
  static final Uri _apiUri = Uri.https(
    'api.openweathermap.org',
    '/data/2.5/weather',
    {
      'q': 'Santa Maria,PH', // 🇵🇭 More accurate city name
      'appid': '09e89fba7e566c22df9bb2a871f54b46', // Your OpenWeather API key
      'units': 'metric',
    },
  );

  // 🌡️ Cached weather data
  static Map<String, dynamic> _cachedWeather = {
    'temp': 0.0,
    'humidity': 0,
    'condition': 'Loading...',
  };
  static bool _isRaining = false;

  static Timer? _refreshTimer;

  // 🌦️ Fetch and update weather data
  static Future<void> _fetchWeather() async {
    try {
      final response = await http
          .get(_apiUri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final main = data['main'] ?? {};
        final weatherList = (data['weather'] as List?) ?? [];

        final condition = weatherList.isNotEmpty
            ? (weatherList.first['main'] ?? 'Unknown')
            : 'Unknown';

        final hasRain = data['rain'] != null;
        final rainingNow = condition.toLowerCase().contains('rain') || hasRain;

        // ✅ Update cached data
        _cachedWeather = {
          'temp': main['temp'] ?? _cachedWeather['temp'],
          'humidity': main['humidity'] ?? _cachedWeather['humidity'],
          'condition': condition,
        };
        _isRaining = rainingNow;

        print("✅ Weather updated (Santa Maria): $_cachedWeather");
      } else {
        print('⚠️ Weather API error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Weather fetch failed (keeping old data): $e');
    }
  }

  // 🔁 Start automatic refresh every 1 minute
  static void startAutoRefresh() {
    _refreshTimer?.cancel();
    _fetchWeather(); // Fetch immediately once
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      print('🔄 Auto-refreshing weather data (Santa Maria)...');
      _fetchWeather();
    });
  }

  // 🧹 Stop refreshing when app closes or dashboard unmounts
  static void stopAutoRefresh() {
    _refreshTimer?.cancel();
  }

  // 📊 Getters for current weather
  static Map<String, dynamic> get currentWeather => _cachedWeather;
  static bool get isRaining => _isRaining;

  // ✅ Added for Dashboard compatibility
  static Future<bool> isRainingNow() async {
    await _fetchWeather();
    return _isRaining;
  }

  static Future<Map<String, dynamic>> getWeatherDetails() async {
    await _fetchWeather();
    return _cachedWeather;
  }

  // 🌦️ 5-day forecast (for WeatherForecastCard)
  static Future<List<Map<String, dynamic>>> getFiveDayForecast() async {
    final Uri forecastUri =
        Uri.https('api.openweathermap.org', '/data/2.5/forecast', {
          'q': 'Santa Maria,PH',
          'appid': '09e89fba7e566c22df9bb2a871f54b46',
          'units': 'metric',
        });

    try {
      final response = await http
          .get(forecastUri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['list'];
        final Map<String, Map<String, dynamic>> daily = {};

        for (var entry in list) {
          final dt = DateTime.fromMillisecondsSinceEpoch(entry['dt'] * 1000);
          final day = _getDayName(dt.weekday);
          final temp = entry['main']['temp'];
          final humidity = entry['main']['humidity'];
          final condition = entry['weather'][0]['main'];
          final rain = entry['rain']?['3h'] ?? 0;

          // Only keep one forecast per day (latest replaces earlier)
          daily[day] = {
            'day': day,
            'temp': temp.toStringAsFixed(0),
            'humidity': humidity,
            'condition': condition,
            'rainChance': (rain > 0) ? 70 : 10,
          };
        }

        return daily.values.take(5).toList();
      } else {
        print("⚠️ Forecast API error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("❌ Forecast fetch failed: $e");
      return [];
    }
  }

  // 🗓️ Helper: Convert weekday number to name
  static String _getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return 'Day';
    }
  }
}
