import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/controller_mode.dart';
import '../models/settings_preferences.dart';
import '../services/settings_service.dart';
import '../services/sound_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SettingsPreferences _preferences = const SettingsPreferences.defaults();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await SettingsService.instance.load();
      if (!mounted) {
        return;
      }
      setState(() {
        _preferences = preferences;
        _loading = false;
      });
    } on Object catch (exception, stackTrace) {
      debugPrint('SETTINGS_LOAD_ERROR: $exception');
      debugPrint('SETTINGS_LOAD_STACK: $stackTrace');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _saveControllerMode(ControllerMode mode) async {
    if (mode == _preferences.controllerMode) {
      return;
    }

    setState(() {
      _preferences = _preferences.copyWith(controllerMode: mode);
    });
    await _persist(
      controllerMode: mode,
      soundEnabled: _preferences.soundEnabled,
    );
  }

  Future<void> _saveSound(bool enabled) async {
    setState(() {
      _preferences = _preferences.copyWith(soundEnabled: enabled);
    });

    await _persist(
      controllerMode: _preferences.controllerMode,
      soundEnabled: enabled,
    );
    if (enabled && mounted) {
      await SoundService.instance.playButton(enabled: true);
    }
  }

  Future<void> _persist({
    required ControllerMode controllerMode,
    required bool soundEnabled,
  }) async {
    try {
      await SettingsService.instance.save(
        controllerMode: controllerMode,
        soundEnabled: soundEnabled,
      );
    } on Object catch (exception, stackTrace) {
      debugPrint('SETTINGS_SAVE_ERROR: $exception');
      debugPrint('SETTINGS_SAVE_STACK: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan pengaturan')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF123654), AppColors.deepNavy],
          ),
        ),
        child: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.cyan),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                          tooltip: 'Kembali',
                          color: AppColors.white,
                        ),
                        const Expanded(
                          child: Text(
                            'PENGATURAN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 28),
                    _SettingsCard(
                      title: 'Kontrol Permainan',
                      child: RadioGroup<ControllerMode>(
                        groupValue: _preferences.controllerMode,
                        onChanged: (mode) {
                          if (mode != null) {
                            _saveControllerMode(mode);
                          }
                        },
                        child: Column(
                          children: [
                            _ControllerOption(
                              mode: ControllerMode.gestureSwipe,
                              title: 'Gesture Swipe',
                              subtitle: 'Geser arena untuk mengubah arah',
                              icon: Icons.swipe_rounded,
                              selected:
                                  _preferences.controllerMode ==
                                  ControllerMode.gestureSwipe,
                              onTap: () => _saveControllerMode(
                                ControllerMode.gestureSwipe,
                              ),
                            ),
                            const Divider(color: Color(0x332D4B66)),
                            _ControllerOption(
                              mode: ControllerMode.directionalButtons,
                              title: 'Directional Buttons',
                              subtitle: 'Gunakan tombol arah',
                              icon: Icons.gamepad_rounded,
                              selected:
                                  _preferences.controllerMode ==
                                  ControllerMode.directionalButtons,
                              onTap: () => _saveControllerMode(
                                ControllerMode.directionalButtons,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SettingsCard(
                      title: 'Suara',
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Efek Suara',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: const Text(
                          'Suara makan, game over, dan tombol',
                          style: TextStyle(color: AppColors.softGray),
                        ),
                        activeThumbColor: AppColors.emerald,
                        value: _preferences.soundEnabled,
                        onChanged: _saveSound,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.navySurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cyan.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.cyan,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ControllerOption extends StatelessWidget {
  const _ControllerOption({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final ControllerMode mode;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = selected ? AppColors.emerald : AppColors.softGray;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: accent, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.softGray,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Radio<ControllerMode>(value: mode, activeColor: AppColors.emerald),
          ],
        ),
      ),
    );
  }
}
