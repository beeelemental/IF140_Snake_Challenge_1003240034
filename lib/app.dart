import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/settings_service.dart';

class SnakeChallengeApp extends StatefulWidget {
  const SnakeChallengeApp({super.key});

  @override
  State<SnakeChallengeApp> createState() => _SnakeChallengeAppState();
}

class _SnakeChallengeAppState extends State<SnakeChallengeApp> {
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      await SettingsService.instance.load();
    } on Object catch (exception, stackTrace) {
      debugPrint('APP_SETTINGS_LOAD_ERROR: $exception');
      debugPrint('APP_SETTINGS_LOAD_STACK: $stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snake Challenge',
      debugShowCheckedModeBanner: false,
      theme: buildSnakeChallengeTheme(),
      home: const SplashScreen(),
    );
  }
}
