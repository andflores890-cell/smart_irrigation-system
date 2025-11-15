import 'package:flutter/material.dart';

class SystemOnlineCard extends StatelessWidget {
  const SystemOnlineCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.green, size: 32),
            SizedBox(width: 16),
            Text(
              'System Status: Online',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            Spacer(),
            Text('Updated: Just now', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
