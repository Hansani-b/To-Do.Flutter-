import 'package:flutter/material.dart';
import 'theme.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';

class MomentumApp extends StatelessWidget {
  const MomentumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Momentum',
      debugShowCheckedModeBanner: false,
      theme: buildMomentumTheme(),
      initialRoute: '/',
      routes: {
        '/': (c) => const LoginScreen(),
        '/register': (c) => const RegisterScreen(),
        '/dashboard': (c) => const DashboardScreen(),
      },
    );
  }
}
