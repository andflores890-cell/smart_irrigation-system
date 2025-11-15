import 'dart:async';
import 'package:flutter/material.dart';
import 'package:myapp/Widget/sidebar_menu.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'Widget/sensor_card.dart';
import '../weather_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isSidebarVisible = true;
  String _username = 'User';

  bool? _isRaining;
  Map<String, dynamic>? _weather;

  double _currentMoisture = 70;
  double _currentTemp = 0;
  double _currentHumidity = 0;
  String _currentWaterLevel = 'Unknown';

  double _moistureThreshold = 40;
  DateTime? _nextWaterSchedule;

  final supabase = Supabase.instance.client;
  RealtimeChannel? _soilChannel;
  RealtimeChannel? _envChannel;
  RealtimeChannel? _waterChannel;

  final Map<String, double> plantMoistureMap = {
    'Peace Lily': 70,
    'Orchid': 60,
    'Rose': 65,
    'Sunflower': 55,
    'Tulip': 50,
    'Lavender': 45,
    'Daisy': 60,
    'Marigold': 50,
    'Hydrangea': 80,
    'Chrysanthemum': 65,
    'Boston Fern': 75,
    'Ficus': 65,
    'Areca Palm': 60,
    'Spider Plant': 70,
    'Monstera': 65,
    'Pothos': 55,
    'ZZ Plant': 45,
    'Dracaena': 50,
    'Snake Plant': 35,
    'Aloe Vera': 30,
    'Basil': 60,
    'Mint': 70,
    'Cilantro': 65,
    'Parsley': 60,
    'Thyme': 45,
    'Rosemary': 40,
    'Oregano': 50,
    'Chives': 55,
    'Lemongrass': 65,
    'Sage': 45,
    'Maple': 55,
    'Oak': 50,
    'Pine': 40,
    'Coconut Palm': 75,
    'Banana': 80,
    'Mango': 65,
    'Papaya': 70,
    'Avocado': 60,
    'Citrus (Lemon)': 55,
    'Guava': 60,
    'Cactus': 25,
    'Agave': 30,
    'Haworthia': 35,
    'Echeveria': 30,
    'Jade Plant': 40,
    'Sedum': 35,
    'Kalanchoe': 40,
    'Aloe': 35,
    'Euphorbia': 30,
    'Lithops (Living Stone)': 20,
  };

  String _selectedPlant = 'Peace Lily';

  @override
  void initState() {
    super.initState();
    WeatherService.startAutoRefresh();

    Timer.periodic(const Duration(minutes: 1), (timer) {
      if (!mounted) return;
      _loadWeather();
      _loadSoilData();
      _loadEnvironmentData();
      _loadWaterLevelData();
    });

    Future.delayed(const Duration(seconds: 2), _loadWeather);
    _loadSoilData();
    _loadEnvironmentData();
    _loadWaterLevelData();

    _subscribeSoilRealtime();
    _subscribeEnvRealtime();
    _subscribeWaterRealtime();
  }

  @override
  void dispose() {
    WeatherService.stopAutoRefresh();
    _soilChannel?.unsubscribe();
    _envChannel?.unsubscribe();
    _waterChannel?.unsubscribe();
    super.dispose();
  }

  // WEATHER
  Future<void> _loadWeather() async {
    try {
      final raining = await WeatherService.isRainingNow();
      final details = await WeatherService.getWeatherDetails();
      if (!mounted) return;
      setState(() {
        _isRaining = raining;
        _weather = details;
      });
    } catch (e) {
      debugPrint('❌ Error loading weather: $e');
      setState(() {
        _isRaining = false;
        _weather = {'temp': 0, 'humidity': 0, 'condition': 'Error'};
      });
    }
  }

  // SOIL
  Future<void> _loadSoilData() async {
    try {
      final rows = await supabase
          .from('soil_data')
          .select('moisture_percent, status, id')
          .order('id', ascending: false)
          .limit(1);
      if (rows.isNotEmpty) {
        setState(() {
          _currentMoisture = (rows.first['moisture_percent'] as num).toDouble();
        });
      }
    } catch (e) {
      debugPrint('❌ Error loading soil_data: $e');
    }
  }

  // ENVIRONMENT
  Future<void> _loadEnvironmentData() async {
    try {
      final rows = await supabase
          .from('environment_data')
          .select('temperature, humidity, id')
          .order('id', ascending: false)
          .limit(1);
      if (rows.isNotEmpty) {
        setState(() {
          _currentTemp = (rows.first['temperature'] ?? 0).toDouble();
          _currentHumidity = (rows.first['humidity'] ?? 0).toDouble();
        });
      }
    } catch (e) {
      debugPrint('❌ Error loading environment_data: $e');
    }
  }

  // WATER
  Future<void> _loadWaterLevelData() async {
    try {
      final rows = await supabase
          .from('water_level')
          .select('status, id')
          .order('id', ascending: false)
          .limit(1);
      if (rows.isNotEmpty) {
        setState(() {
          _currentWaterLevel = (rows.first['status'] ?? 'Unknown').toString();
        });
      }
    } catch (e) {
      debugPrint('❌ Error loading water_level: $e');
    }
  }

  // REALTIME SUBSCRIPTIONS
  void _subscribeSoilRealtime() {
    _soilChannel = supabase
        .channel('soil_data_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'soil_data',
          callback: (payload) {
            final data = payload.newRecord;
            if (data != null && mounted) {
              setState(() {
                _currentMoisture = (data['moisture_percent'] as num).toDouble();
              });
            }
          },
        )
        .subscribe();
  }

  void _subscribeEnvRealtime() {
    _envChannel = supabase
        .channel('environment_data_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'environment_data',
          callback: (payload) {
            final data = payload.newRecord;
            if (data != null && mounted) {
              setState(() {
                _currentTemp = (data['temperature'] ?? 0).toDouble();
                _currentHumidity = (data['humidity'] ?? 0).toDouble();
              });
            }
          },
        )
        .subscribe();
  }

  void _subscribeWaterRealtime() {
    _waterChannel = supabase
        .channel('water_level_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'water_level',
          callback: (payload) {
            final data = payload.newRecord;
            if (data != null && mounted) {
              setState(() {
                _currentWaterLevel = (data['status'] ?? 'Unknown').toString();
              });
            }
          },
        )
        .subscribe();
  }

  // WATERING ACTIONS
  void _startWaterNow() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('💧 Watering started...')));
    setState(() {
      _currentMoisture += 10;
      if (_currentMoisture > 100) _currentMoisture = 100;
    });
  }

  Future<void> _scheduleWatering(BuildContext context) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime == null) return;

    final scheduled = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    setState(() => _nextWaterSchedule = scheduled);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '🕒 Watering scheduled for '
          '${scheduled.day}/${scheduled.month}/${scheduled.year} at ${pickedTime.format(context)}',
        ),
      ),
    );
  }

  void _updateThreshold(double value) {
    setState(() => _moistureThreshold = value);
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // ⭐ SIDEBAR WITH ANIMATED WIDTH
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: _isSidebarVisible ? 250 : 0,
            child: _isSidebarVisible
                ? SidebarMenu(isLoggedIn: true, username: _username)
                : null,
          ),

          // ⭐ MAIN CONTENT
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              color: const Color(0xFFF3F4F6),
              child: ListView(
                children: [
                  // ⭐ HAMBURGER BUTTON LIKE YOUR SCREENSHOT
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(
                        Icons.menu,
                        size: 28,
                        color: Colors.black87,
                      ),
                      onPressed: () {
                        setState(() {
                          _isSidebarVisible = !_isSidebarVisible;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ---------------- STATUS CARD ----------------
                  Card(
                    color: Colors.green[100],
                    child: const ListTile(
                      leading: Icon(Icons.check_circle, color: Colors.green),
                      title: Text(
                        "System Online",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---------------- WEATHER ----------------
                  if (_weather != null)
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Icon(
                              _isRaining == true
                                  ? Icons.beach_access
                                  : Icons.wb_sunny,
                              color: _isRaining == true
                                  ? Colors.blue
                                  : Colors.orange,
                              size: 36,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${_weather!['temp']}°C',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_weather!['condition']}',
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ---------------- PLANT SELECTOR ----------------
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Select Your Plant:",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        DropdownButton<String>(
                          value: _selectedPlant,
                          isExpanded: true,
                          items: plantMoistureMap.keys
                              .map(
                                (plant) => DropdownMenuItem<String>(
                                  value: plant,
                                  child: Text(plant),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedPlant = value;
                                _moistureThreshold =
                                    plantMoistureMap[value] ?? 50;
                              });
                            }
                          },
                        ),
                        Text(
                          "Ideal Moisture Level: ${plantMoistureMap[_selectedPlant]}%",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---------------- WATERING CONTROL ----------------
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "💧 Watering Control",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: _startWaterNow,
                              icon: const Icon(Icons.water_drop),
                              label: const Text("Water Now"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () => _scheduleWatering(context),
                              icon: const Icon(Icons.schedule),
                              label: const Text("Schedule Watering"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_nextWaterSchedule != null)
                          Text(
                            "Next Watering: ${_nextWaterSchedule!.day}/${_nextWaterSchedule!.month}/${_nextWaterSchedule!.year} "
                            "at ${_nextWaterSchedule!.hour.toString().padLeft(2, '0')}:${_nextWaterSchedule!.minute.toString().padLeft(2, '0')}",
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        const SizedBox(height: 20),
                        Text(
                          "Moisture Threshold: ${_moistureThreshold.toStringAsFixed(0)}%",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Slider(
                          value: _moistureThreshold,
                          min: 10,
                          max: 100,
                          divisions: 18,
                          activeColor: Colors.teal,
                          onChanged: _updateThreshold,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---------------- SENSOR READINGS ----------------
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sensor Readings',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Wrap(
                            spacing: 20,
                            runSpacing: 20,
                            alignment: WrapAlignment.center,
                            children: [
                              SensorCircle(
                                label: 'Soil\nMoisture',
                                value:
                                    '${_currentMoisture.toStringAsFixed(0)}%',
                                color: Colors.green,
                              ),
                              SensorCircle(
                                label: 'Humidity',
                                value:
                                    '${_currentHumidity.toStringAsFixed(1)}%',
                                color: Colors.teal,
                              ),
                              SensorCircle(
                                label: 'Temperature',
                                value: '${_currentTemp.toStringAsFixed(1)}°C',
                                color: Colors.orange,
                              ),
                              SensorCircle(
                                label: 'Water\nLevel',
                                value: _currentWaterLevel,
                                color: _currentWaterLevel == "OK"
                                    ? Colors.blue
                                    : _currentWaterLevel == "LOW"
                                    ? Colors.orange
                                    : Colors.red,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
