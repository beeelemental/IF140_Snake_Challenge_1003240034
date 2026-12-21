import 'package:shared_preferences/shared_preferences.dart';

import '../models/controller_mode.dart';
import '../models/settings_preferences.dart';

class SettingsService {
  SettingsService({Future<SharedPreferences> Function()? preferencesLoader})
    : _preferencesLoader = preferencesLoader ?? SharedPreferences.getInstance;

  static final SettingsService instance = SettingsService();

  static const _controllerModeKey = 'settings.controller_mode';
  static const _soundEnabledKey = 'settings.sound_enabled';

  final Future<SharedPreferences> Function() _preferencesLoader;
  Future<SettingsPreferences>? _loadFuture;
  SettingsPreferences? _cachedPreferences;

  Future<SettingsPreferences> load() {
    if (_cachedPreferences != null) {
      return Future.value(_cachedPreferences);
    }
    return _loadFuture ??= _loadPreferences();
  }

  Future<void> save({
    ControllerMode? controllerMode,
    bool? soundEnabled,
  }) async {
    final preferences = await _preferencesLoader();
    final current = await load();

    if (controllerMode != null) {
      await preferences.setString(_controllerModeKey, controllerMode.name);
    }
    if (soundEnabled != null) {
      await preferences.setBool(_soundEnabledKey, soundEnabled);
    }

    _cachedPreferences = current.copyWith(
      controllerMode: controllerMode,
      soundEnabled: soundEnabled,
    );
  }

  Future<SettingsPreferences> _loadPreferences() async {
    final preferences = await _preferencesLoader();
    final settings = SettingsPreferences(
      controllerMode: ControllerMode.fromStorage(
        preferences.getString(_controllerModeKey),
      ),
      soundEnabled: preferences.getBool(_soundEnabledKey) ?? true,
    );
    _cachedPreferences = settings;
    return settings;
  }
}
