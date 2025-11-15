import 'package:flutter/material.dart';
import '../weather_service.dart';

class WeatherForecastCard extends StatefulWidget {
  const WeatherForecastCard({super.key});

  @override
  State<WeatherForecastCard> createState() => _WeatherForecastCardState();
}

class _WeatherForecastCardState extends State<WeatherForecastCard> {
  List<Map<String, dynamic>> _forecast = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadForecast();
  }

  Future<void> _loadForecast() async {
    try {
      final forecastData = await WeatherService.getFiveDayForecast();
      setState(() {
        _forecast = forecastData;
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Error fetching forecast: $e");
      setState(() {
        _forecast = [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Weather Forecast',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_forecast.isNotEmpty)
                    Row(
                      children: [
                        Icon(
                          _getWeatherIcon(_forecast[0]['condition']),
                          color: Colors.orange,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${_forecast[0]['temp']}°C',
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(width: 8),
                        Text(_forecast[0]['condition']),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Humidity ${_forecast[0]['humidity']}%'),
                            Text('Rain Chance ${_forecast[0]['rainChance']}%'),
                          ],
                        ),
                      ],
                    )
                  else
                    const Text("No forecast data available."),
                  const Divider(height: 24),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _forecast
                        .take(5)
                        .map(
                          (day) => weatherDay(
                            day['day'],
                            _getWeatherIcon(day['condition']),
                            day['condition'],
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
      ),
    );
  }

  static Widget weatherDay(String day, IconData icon, String desc) {
    return Column(
      children: [
        Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 4),
        Text(desc, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  IconData _getWeatherIcon(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains('rain')) return Icons.beach_access;
    if (condition.contains('cloud')) return Icons.cloud;
    if (condition.contains('clear')) return Icons.wb_sunny;
    if (condition.contains('storm')) return Icons.flash_on;
    return Icons.wb_cloudy;
  }
}
