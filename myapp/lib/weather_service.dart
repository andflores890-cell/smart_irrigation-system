import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // ✅ Use Uri.https to safely build the URL
  static final Uri _apiUri = Uri.https(
    'api.openweathermap.org',
    '/data/2.5/weather',
    {
      'q': 'Quezon City', // You can change this city
      'appid': '09e89fba7e566c22df9bb2a871f54b46', // Your OpenWeather API key
      'units': 'metric',
    },
  );

  // 🌦️ Check if it's raining right now
  static Future<bool> isRainingNow() async {
    try {
      final response = await http
          .get(_apiUri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final weatherList = (data['weather'] as List?) ?? [];
        final weather = weatherList.isNotEmpty
            ? (weatherList.first['main']?.toString().toLowerCase() ?? '')
            : '';

        final hasRain = data['rain'] != null;

        return weather.contains('rain') || hasRain;
      } else {
        print('⚠️ Weather API error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Error fetching weather: $e');
      return false;
    }
  }

  // 🌡️ Get temperature, humidity, and weather condition
  static Future<Map<String, dynamic>> getWeatherDetails() async {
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

        return {
          'temp': main['temp'] ?? 0,
          'humidity': main['humidity'] ?? 0,
          'condition': condition,
        };
      } else {
        print('⚠️ Failed to load weather data: ${response.statusCode}');
        return {'temp': 0, 'humidity': 0, 'condition': 'Error'};
      }
    } catch (e) {
      print('❌ Exception while loading weather: $e');
      return {'temp': 0, 'humidity': 0, 'condition': 'Error'};
    }
  }
}
