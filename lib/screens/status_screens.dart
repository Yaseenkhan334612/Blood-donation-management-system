import 'package:flutter/material.dart';

import '../services.dart';
import '../theme.dart';
import '../widgets.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Logo(),
              SizedBox(height: 20),
              CircularProgressIndicator(color: kRed),
            ],
          ),
        ),
      );
}

class StatusScreen extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const StatusScreen({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(color: kSoft, shape: BoxShape.circle),
                  child: Icon(icon, size: 42, color: kRed),
                ),
                const SizedBox(height: 22),
                Text(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text(message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kMuted, height: 1.5)),
                const SizedBox(height: 28),
                BigButton('Log out', outlined: true, onPressed: Svc.logout),
              ],
            ),
          ),
        ),
      );
}
