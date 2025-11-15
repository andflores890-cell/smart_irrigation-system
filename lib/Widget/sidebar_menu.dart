import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SidebarMenu extends StatelessWidget {
  final bool isLoggedIn;
  final String username;
  final int alertCount;

  const SidebarMenu({
    super.key,
    required this.isLoggedIn,
    required this.username,
    this.alertCount = 3,
  });

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacementNamed(context, '/login');
  }

  Widget sidebarItem(IconData icon, String title, {bool isActive = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? Colors.white.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D8BFF), Color(0xFF18C79C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                const Icon(
                  Icons.water_drop_outlined,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(height: 8),
                const Text(
                  'AquaGrow',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Arduino',
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  isLoggedIn ? username : 'Guest',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          GestureDetector(
            onTap: () {
              Navigator.pushReplacementNamed(context, '/dashboard');
            },
            child: sidebarItem(Icons.home, 'Dashboard', isActive: true),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pushReplacementNamed(context, '/notifications');
            },
            child: sidebarItem(Icons.notifications, 'Notifications'),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pushReplacementNamed(context, '/history');
            },
            child: sidebarItem(Icons.history, 'History'),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pushReplacementNamed(context, '/settings');
            },
            child: sidebarItem(Icons.settings, 'Settings'),
          ),
          const Spacer(),
          if (isLoggedIn)
            TextButton.icon(
              onPressed: () => _logout(context),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.red.withOpacity(0.2),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
            ),
        ],
      ),
    );
  }
}
