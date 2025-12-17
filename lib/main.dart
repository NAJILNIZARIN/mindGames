import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'theme.dart';
import 'views/onboarding_view.dart';
import 'views/home_view.dart';
import 'views/mind_reader_view.dart';
import 'views/unfair_iq_view.dart';
import 'views/ghost_radar_view.dart';
import 'views/career_predictor_view.dart';
import 'views/scream_meter_view.dart';
import 'views/lucky_finger_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Mind Games',
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const OnboardingView()),
        GetPage(name: '/home', page: () => const HomeView()),
        GetPage(name: '/mind-reader', page: () => const MindReaderView()),
        GetPage(name: '/unfair-iq', page: () => const UnfairIQView()),
        GetPage(name: '/ghost-radar', page: () => const GhostRadarView()),
        GetPage(
          name: '/career-predictor',
          page: () => const CareerPredictorView(),
        ),
        GetPage(name: '/scream-meter', page: () => const ScreamMeterView()),
        GetPage(name: '/lucky-finger', page: () => const LuckyFingerView()),
      ],
      debugShowCheckedModeBanner: false,
    );
  }
}
