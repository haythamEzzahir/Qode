import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../providers/auth_provider.dart';

/// Figma frame 1 (Logo). Loads the local account state, then opens
/// onboarding (first launch), login (logged out) or home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _route());
  }

  Future<void> _route() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isInitialized) {
      await auth.initialize();
    }
    if (!mounted) {
      return;
    }
    final String next;
    if (!auth.hasSeenOnboarding) {
      next = AppRoutes.onboarding;
    } else if (!auth.isLoggedIn) {
      next = AppRoutes.login;
    } else {
      next = AppRoutes.home;
    }
    Navigator.of(context).pushReplacementNamed(next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 183,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: 18),
            Text(
              'Qode',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.black,
                fontSize: 57,
                height: 1.2,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
