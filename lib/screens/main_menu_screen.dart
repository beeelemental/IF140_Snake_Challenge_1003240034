import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'leaderboard_screen.dart';
import 'level_selection_screen.dart';
import 'settings_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  static const _menuItems = <_MenuItem>[
    _MenuItem(
      label: 'Mulai Bermain',
      icon: Icons.play_arrow_rounded,
      isPrimary: true,
    ),
    _MenuItem(label: 'Leaderboard', icon: Icons.emoji_events_rounded),
    _MenuItem(label: 'Pengaturan', icon: Icons.tune_rounded),
    _MenuItem(label: 'Tentang', icon: Icons.info_outline_rounded),
  ];

  void _showUnavailableFeature(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Fitur akan tersedia pada sesi berikutnya'),
        ),
      );
  }

  void _openLevelSelection(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LevelSelectionScreen()),
    );
  }

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 60,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _MenuHeader(),
                      const SizedBox(height: 34),
                      ..._menuItems.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _MenuButton(
                            item: item,
                            onPressed: () => switch (item.label) {
                              'Mulai Bermain' => _openLevelSelection(context),
                              'Leaderboard' => _openScreen(
                                context,
                                const LeaderboardScreen(),
                              ),
                              'Pengaturan' => _openScreen(
                                context,
                                const SettingsScreen(),
                              ),
                              _ => _showUnavailableFeature(context),
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.navySurface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cyan.withValues(alpha: 0.12)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          const SnakeLogo(size: 76),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SNAKE CHALLENGE',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.white,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Eat. Grow. Survive.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.softGray),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatefulWidget {
  const _MenuButton({required this.item, required this.onPressed});

  final _MenuItem item;
  final VoidCallback onPressed;

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (_pressed != pressed) {
      setState(() => _pressed = pressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPrimary = widget.item.isPrimary;
    final foreground = isPrimary ? AppColors.deepNavy : AppColors.white;

    return AnimatedScale(
      scale: _pressed ? 0.975 : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? const LinearGradient(
                  colors: [AppColors.emerald, Color(0xFF21C57A)],
                )
              : null,
          color: isPrimary ? null : AppColors.navySurface,
          borderRadius: BorderRadius.circular(18),
          border: isPrimary
              ? null
              : Border.all(color: AppColors.cyan.withValues(alpha: 0.16)),
          boxShadow: [
            BoxShadow(
              color: isPrimary
                  ? AppColors.emerald.withValues(alpha: 0.22)
                  : const Color(0x22000000),
              blurRadius: isPrimary ? 18 : 10,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            splashColor: AppColors.cyan.withValues(alpha: 0.18),
            highlightColor: AppColors.cyan.withValues(alpha: 0.08),
            onTapDown: (_) => _setPressed(true),
            onTapCancel: () => _setPressed(false),
            onTapUp: (_) => _setPressed(false),
            onTap: widget.onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Icon(widget.item.icon, color: foreground, size: 24),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.item.label,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: foreground.withValues(alpha: 0.72),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.label,
    required this.icon,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final bool isPrimary;
}
