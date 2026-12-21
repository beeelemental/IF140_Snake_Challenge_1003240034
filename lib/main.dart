import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';

Future<void> main() async {
  debugPrint('MAIN_START');
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('BINDING_INITIALIZED');

  debugPrint('ORIENTATION_START');
  try {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    debugPrint('ORIENTATION_COMPLETE');
  } catch (exception, stackTrace) {
    debugPrint('ORIENTATION_ERROR');
    debugPrint('Exception: $exception');
    debugPrint('Stack trace: $stackTrace');
    rethrow;
  }

  debugPrint('RUNAPP_START');
  runApp(const SnakeChallengeApp());
  debugPrint('RUNAPP_COMPLETE');
}
