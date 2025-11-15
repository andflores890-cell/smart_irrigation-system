import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // Example notifications (replace these later with real data)
  final List<Map<String, dynamic>> _notifications = [
    {
      'icon': Icons.water_drop,
      'title': 'Low Soil Moisture Detected',
      'message': 'Your Peace Lily needs watering soon.',
      'time': '2 min ago',
      'color': Colors.orange,
    },
    {
      'icon': Icons.cloud,
      'title': 'Rain Detected',
      'message': 'It’s currently raining in Santa Maria, Bulacan.',
      'time': '10 min ago',
      'color': Colors.blue,
    },
    {
      'icon': Icons.thermostat,
      'title': 'High Temperature Alert',
      'message': 'Temperature has reached 34°C — consider shade protection.',
      'time': '1 hour ago',
      'color': Colors.redAccent,
    },
    {
      'icon': Icons.eco,
      'title': 'System Online',
      'message': 'All sensors are active and reporting normally.',
      'time': '2 hours ago',
      'color': Colors.green,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.green,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/dashboard');
          },
        ),
      ),
      backgroundColor: Colors.grey[100],
      body: _notifications.isEmpty
          ? const Center(
              child: Text(
                "No new notifications",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notif = _notifications[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: notif['color'].withOpacity(0.2),
                      child: Icon(notif['icon'], color: notif['color']),
                    ),
                    title: Text(
                      notif['title'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(notif['message']),
                    trailing: Text(
                      notif['time'],
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
