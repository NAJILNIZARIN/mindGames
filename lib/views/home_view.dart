import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mind Games'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
          _buildGameCard(
            context,
            title: 'Mind Reader',
            icon: Icons.psychology_alt,
            color: const Color(0xFF00C8FF),
            onTap: () => Get.toNamed('/mind-reader'),
          ),
          const SizedBox(height: 20),
          _buildGameCard(
            context,
            title: 'Unfair IQ Test',
            icon: Icons.lightbulb_outline,
            color: Colors.redAccent,
            onTap: () => Get.toNamed('/unfair-iq'),
          ),
          const SizedBox(height: 20),
          _buildGameCard(
            context,
            title: 'Ghost Radar',
            icon: Icons.radar,
            color: Colors.greenAccent,
            onTap: () => Get.toNamed('/ghost-radar'),
          ),
          const SizedBox(height: 20),
          _buildGameCard(
            context,
            title: 'Career Predictor',
            icon: Icons.work_outline,
            color: Colors.orangeAccent,
            onTap: () => Get.toNamed('/career-predictor'),
          ),
          const SizedBox(height: 20),
          _buildGameCard(
            context,
            title: 'Scream Power Meter',
            icon: Icons.mic,
            color: Colors.redAccent,
            onTap: () => Get.toNamed('/scream-meter'),
          ),
          const SizedBox(height: 20),
          _buildGameCard(
            context,
            title: 'Lucky Finger Dare',
            icon: Icons.fingerprint,
            color: Colors.purpleAccent,
            onTap: () => Get.toNamed('/lucky-finger'),
          ),
            ],
          ),
          // Test Crashlytics button (remove in production)
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.red,
              onPressed: () {
                // Test crash for Crashlytics
                FirebaseCrashlytics.instance.crash();
              },
              child: const Icon(Icons.bug_report, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(width: 20),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
