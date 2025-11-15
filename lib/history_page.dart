import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'Widget/sidebar_menu.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> soilLogs = [];
  List<Map<String, dynamic>> envLogs = [];
  List<Map<String, dynamic>> pumpLogs = [];
  List<Map<String, dynamic>> waterLogs = [];

  bool _loading = true;
  bool _isSidebarVisible = true;
  final String _username = "User";

  @override
  void initState() {
    super.initState();
    _fetchAllData();
  }

  // ---------------- FETCH ALL DATA ----------------
  Future<void> _fetchAllData() async {
    try {
      // 🌱 soil_data
      final soil = await supabase
          .from('soil_data')
          .select('id, moisture_percent, status, device, inserted_at')
          .order('inserted_at', ascending: false)
          .limit(20);

      // 🌡 environment_data
      final env = await supabase
          .from('environment_data')
          .select('id, temperature, humidity, device, inserted_at')
          .order('inserted_at', ascending: false)
          .limit(20);

      // ⚡ pump_log  ← FIXED HERE
      final pump = await supabase
          .from('pump_log')
          .select('id, device, status, reason, timestamp')
          .order('timestamp', ascending: false)
          .limit(20);

      // 💧 water_level
      final water = await supabase
          .from('water_level')
          .select('id, status, device, inserted_at')
          .order('inserted_at', ascending: false)
          .limit(20);

      setState(() {
        soilLogs = List<Map<String, dynamic>>.from(soil);
        envLogs = List<Map<String, dynamic>>.from(env);
        pumpLogs = List<Map<String, dynamic>>.from(pump);
        waterLogs = List<Map<String, dynamic>>.from(water);
        _loading = false;
      });
    } catch (e) {
      debugPrint("❌ Error fetching history: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error fetching history: $e')));
      }
      setState(() => _loading = false);
    }
  }

  // ---------------- REUSABLE LOG CARD ----------------
  Widget _buildLogCard(
    String title,
    List<Map<String, dynamic>> data,
    List<String> fields,
    String timeField,
    IconData icon,
    Color color,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 3,
      child: ExpansionTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        children: data.isEmpty
            ? const [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text("No data found."),
                ),
              ]
            : data.map((row) {
                return ListTile(
                  dense: true,
                  title: Text(
                    fields
                        .map((f) => "${f.toUpperCase()}: ${row[f]}")
                        .join(" | "),
                    style: const TextStyle(fontSize: 14),
                  ),
                  subtitle: Text(
                    (row[timeField] ?? '').toString(),
                    style: const TextStyle(color: Colors.grey),
                  ),
                );
              }).toList(),
      ),
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          if (_isSidebarVisible)
            SidebarMenu(isLoggedIn: true, username: _username)
          else
            const SizedBox.shrink(),

          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              color: const Color(0xFFF3F4F6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sidebar toggle
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(Icons.menu),
                      onPressed: () {
                        setState(() {
                          _isSidebarVisible = !_isSidebarVisible;
                        });
                      },
                    ),
                  ),

                  Expanded(
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : ListView(
                            children: [
                              const Text(
                                "📜 System History",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),

                              // ⚡ Pump Activity (FINAL FIXED VERSION)
                              _buildLogCard(
                                "⚡ Pump Activity",
                                pumpLogs,
                                [
                                  'device',
                                  'status',
                                  'reason',
                                ], // show all fields
                                'timestamp', // correct timestamp
                                Icons.electric_bolt,
                                Colors.blue,
                              ),

                              // 🌱 Soil Data
                              _buildLogCard(
                                "🌱 Soil Data",
                                soilLogs,
                                ['device', 'moisture_percent', 'status'],
                                'inserted_at',
                                Icons.grass,
                                Colors.green,
                              ),

                              // 🌡 Environment Data
                              _buildLogCard(
                                "🌡 Environment Data",
                                envLogs,
                                ['device', 'temperature', 'humidity'],
                                'inserted_at',
                                Icons.thermostat,
                                Colors.orange,
                              ),

                              // 💦 Water Level
                              _buildLogCard(
                                "💦 Water Level",
                                waterLogs,
                                ['device', 'status'],
                                'inserted_at',
                                Icons.water_drop,
                                Colors.teal,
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
