import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/auth_service.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthService();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final username = _username.text.trim();
    final password = _password.text;
    if (username.isEmpty || password.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter username and password')));
      return;
    }
    final user = await _auth.login(username, password);
    if (!mounted) return;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid username or password')));
      return;
    }
    Navigator.of(context).pushReplacementNamed('/dashboard', arguments: {'username': username});
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: isWide ? _buildSplit(context) : _buildStacked(context),
          ),
        ),
      ),
    );
  }

  Widget _buildSplit(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _illustration()),
        Expanded(child: Center(child: _loginCard(context))),
      ],
    );
  }

  Widget _buildStacked(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          SizedBox(height: 24),
          _illustration(height: 220),
          const SizedBox(height: 24),
          _loginCard(context),
        ],
      ),
    );
  }

  Widget _illustration({double? height}) {
    return Padding(
      padding: const EdgeInsets.all(48.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: height ?? 420,
              decoration: BoxDecoration(
              gradient: LinearGradient(colors: [kPrimary.withOpacity(0.9), kAccent.withOpacity(0.9)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text('Daily Planner', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 16),
          Text('Focus. Ship. Repeat.', style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _loginCard(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(24),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(12))),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Daily Planner', style: Theme.of(context).textTheme.titleLarge), Text('Your productivity dashboard')])
              ],
            ),
            const SizedBox(height: 18),
            TextField(controller: _username, decoration: const InputDecoration(labelText: 'Username')),
            const SizedBox(height: 12),
            TextField(controller: _password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _signIn, child: const Text('Sign In')),
            const SizedBox(height: 8),
            TextButton(onPressed: () => Navigator.of(context).pushNamed('/register'), child: const Text('Create account')),
          ],
        ),
      ),
    );
  }
}
