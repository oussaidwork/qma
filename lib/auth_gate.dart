import 'package:flutter/material.dart';
import 'services/pocketbase_service.dart';
import 'screens/home_screen.dart';
import 'screens/auth_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final pb = PocketBaseService();
    await pb.initialize();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final pb = PocketBaseService();
    if (pb.isAuthenticated) {
      return const HomeScreen();
    }
    return const AuthScreen();
  }
}
