import 'controller_mode.dart';

class SettingsPreferences {
  const SettingsPreferences({
    required this.controllerMode,
    required this.soundEnabled,
  });

  const SettingsPreferences.defaults()
    : controllerMode = ControllerMode.directionalButtons,
      soundEnabled = true;

  final ControllerMode controllerMode;
  final bool soundEnabled;

  SettingsPreferences copyWith({
    ControllerMode? controllerMode,
    bool? soundEnabled,
  }) {
    return SettingsPreferences(
      controllerMode: controllerMode ?? this.controllerMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
    );
  }
}
