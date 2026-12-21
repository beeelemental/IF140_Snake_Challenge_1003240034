import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snake_challenge/models/controller_mode.dart';
import 'package:snake_challenge/services/settings_service.dart';

void main() {
  test(
    'settings persistence stores controller and sound preferences',
    () async {
      SharedPreferences.setMockInitialValues({});
      final service = SettingsService(
        preferencesLoader: SharedPreferences.getInstance,
      );

      await service.save(
        controllerMode: ControllerMode.gestureSwipe,
        soundEnabled: false,
      );

      final reloaded = SettingsService(
        preferencesLoader: SharedPreferences.getInstance,
      );
      final preferences = await reloaded.load();

      expect(preferences.controllerMode, ControllerMode.gestureSwipe);
      expect(preferences.soundEnabled, isFalse);
    },
  );

  test('invalid controller value falls back safely', () async {
    SharedPreferences.setMockInitialValues({
      'settings.controller_mode': 'invalid',
    });
    final service = SettingsService(
      preferencesLoader: SharedPreferences.getInstance,
    );

    final preferences = await service.load();

    expect(preferences.controllerMode, ControllerMode.directionalButtons);
  });
}
