import 'package:flutter/material.dart';
import 'theme.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';

class DailyPlannerApp extends StatelessWidget {
  const DailyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Planner',
      debugShowCheckedModeBanner: false,
      theme: buildDailyPlannerTheme(),
      initialRoute: '/',
      routes: {
        '/': (c) => const LoginScreen(),
        '/register': (c) => const RegisterScreen(),
        '/dashboard': (c) => const DashboardScreen(),
      },
    );
  }
}
