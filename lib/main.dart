import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Import all your pages
import 'login.dart';
import 'register_page.dart';
import 'dashboard_page.dart';
import 'Widget/notification.dart';
import 'history_page.dart'; // ✅ Make sure this file name matches exactly

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hgnxpeoeisjrrdcxhjrd.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhnbnhwZW9laXNqcnJkY3hoanJkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE4Mjg4NjYsImV4cCI6MjA3NzQwNDg2Nn0.c799IrXu1cELgnvKG8-CdCEMObE9RQMo114hbedg7io',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Irrigation',
      theme: ThemeData(primarySwatch: Colors.green),

      // ✅ Set your initial screen here
      initialRoute: '/login',

      // ✅ Define all your app routes here
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/notifications': (context) => const NotificationScreen(),
        '/history': (context) => const HistoryPage(), // ✅ Added History route
      },
    );
  }
}
