import 'dart:async';

import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../game/direction.dart';
import '../game/game_controller.dart';
import '../models/controller_mode.dart';
import '../models/difficulty.dart';
import '../models/game_state.dart';
import '../models/settings_preferences.dart';
import '../services/settings_service.dart';
import '../services/sound_service.dart';
import 'result_screen.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.difficulty});

  final Difficulty difficulty;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  late final GameController _controller;
  bool _gameOverDialogVisible = false;
  bool _resultNavigationStarted = false;
  bool _settingsLoaded = false;
  ControllerMode _controllerMode = ControllerMode.directionalButtons;
  bool _soundEnabled = true;
  int _previousFoodEaten = 0;
  double _swipeDeltaX = 0;
  double _swipeDeltaY = 0;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      difficulty: widget.difficulty,
      onStateChanged: _handleStateChanged,
    );
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await SettingsService.instance.load();
      if (!mounted) {
        return;
      }
      setState(() {
        _controllerMode = preferences.controllerMode;
        _soundEnabled = preferences.soundEnabled;
        _settingsLoaded = true;
      });
      _controller.start();
    } on Object catch (exception, stackTrace) {
      debugPrint('GAME_SETTINGS_LOAD_ERROR: $exception');
      debugPrint('GAME_SETTINGS_LOAD_STACK: $stackTrace');
      if (!mounted) {
        return;
      }
      const defaults = SettingsPreferences.defaults();
      setState(() {
        _controllerMode = defaults.controllerMode;
        _soundEnabled = defaults.soundEnabled;
        _settingsLoaded = true;
      });
      _controller.start();
    }
  }

  void _handleStateChanged(GameState state) {
    if (!mounted) {
      return;
    }

    if (state.foodEaten > _previousFoodEaten) {
      unawaited(SoundService.instance.playFood(enabled: _soundEnabled));
    }
    _previousFoodEaten = state.foodEaten;

    setState(() {});
    if (state.status == GameStatus.gameOver && !_gameOverDialogVisible) {
      unawaited(SoundService.instance.playGameOver(enabled: _soundEnabled));
      _gameOverDialogVisible = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showGameOverDialog();
        }
      });
    }
  }

  Future<void> _showGameOverDialog() async {
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.navySurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'GAME OVER',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        content: Text(
          'Skor akhir: ${_controller.state.score}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.softGray, fontSize: 17),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('menu'),
            child: const Text('Menu Utama'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop('result'),
            child: const Text('Lihat Hasil'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop('restart'),
            child: const Text('Main Lagi'),
          ),
        ],
      ),
    );

    if (!mounted) {
      return;
    }
    if (result == 'restart') {
      _gameOverDialogVisible = false;
      _previousFoodEaten = 0;
      _controller.restart();
    } else if (result == 'result') {
      _openResult();
    } else {
      _returnToMainMenu();
    }
  }

  void _openResult() {
    if (_resultNavigationStarted) {
      return;
    }
    _resultNavigationStarted = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          score: _controller.state.score,
          difficulty: widget.difficulty,
          foodsEaten: _controller.state.foodEaten,
          saveId:
              '${DateTime.now().microsecondsSinceEpoch}-${widget.difficulty.name}',
        ),
      ),
    );
  }

  Future<void> _showPauseDialog() async {
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.navySurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'JEDA',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Permainan dihentikan sementara.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.softGray),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('menu'),
            child: const Text('Menu Utama'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('restart'),
            child: const Text('Ulangi'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop('resume'),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );

    if (!mounted) {
      return;
    }
    switch (result) {
      case 'resume':
        _controller.resume();
      case 'restart':
        _controller.restart();
      default:
        _returnToMainMenu();
    }
  }

  void _pauseGame() {
    if (_controller.state.status != GameStatus.playing) {
      return;
    }
    _controller.pause();
    _showPauseDialog();
  }

  void _returnToMainMenu() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_settingsLoaded) {
      return const Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF123654), AppColors.deepNavy],
            ),
          ),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.cyan),
          ),
        ),
      );
    }

    final state = _controller.state;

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
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 42,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _GameHud(
                        score: state.score,
                        difficulty: widget.difficulty,
                        onPause: _pauseGame,
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 430),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.navySurface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: AppColors.cyan.withValues(alpha: 0.2),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.cyan.withValues(
                                      alpha: 0.08,
                                    ),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child:
                                    _controllerMode ==
                                        ControllerMode.gestureSwipe
                                    ? GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onPanStart: (_) {
                                          _swipeDeltaX = 0;
                                          _swipeDeltaY = 0;
                                        },
                                        onPanUpdate: (details) {
                                          _swipeDeltaX += details.delta.dx;
                                          _swipeDeltaY += details.delta.dy;
                                        },
                                        onPanEnd: (_) {
                                          final direction = directionForSwipe(
                                            _swipeDeltaX,
                                            _swipeDeltaY,
                                          );
                                          if (direction != null) {
                                            _controller.changeDirection(
                                              direction,
                                            );
                                          }
                                        },
                                        onPanCancel: () {
                                          _swipeDeltaX = 0;
                                          _swipeDeltaY = 0;
                                        },
                                        child: CustomPaint(
                                          painter: _ArenaPainter(state: state),
                                        ),
                                      )
                                    : CustomPaint(
                                        painter: _ArenaPainter(state: state),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_controllerMode == ControllerMode.directionalButtons)
                        _DirectionControls(
                          onDirectionChanged: _controller.changeDirection,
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

class _GameHud extends StatelessWidget {
  const _GameHud({
    required this.score,
    required this.difficulty,
    required this.onPause,
  });

  final int score;
  final Difficulty difficulty;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.navySurface.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SKOR',
                  style: TextStyle(
                    color: AppColors.softGray,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$score',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.emerald.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              difficulty.displayName,
              style: const TextStyle(
                color: AppColors.emerald,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            onPressed: onPause,
            icon: const Icon(Icons.pause_rounded),
            tooltip: 'Jeda',
            iconSize: 28,
            color: AppColors.white,
            style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: AppColors.cyan.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionControls extends StatelessWidget {
  const _DirectionControls({required this.onDirectionChanged});

  final bool Function(Direction direction) onDirectionChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _DirectionButton(
          icon: Icons.keyboard_arrow_up_rounded,
          direction: Direction.up,
          onPressed: onDirectionChanged,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _DirectionButton(
              icon: Icons.keyboard_arrow_left_rounded,
              direction: Direction.left,
              onPressed: onDirectionChanged,
            ),
            const SizedBox(width: 8),
            _DirectionButton(
              icon: Icons.keyboard_arrow_down_rounded,
              direction: Direction.down,
              onPressed: onDirectionChanged,
            ),
            const SizedBox(width: 8),
            _DirectionButton(
              icon: Icons.keyboard_arrow_right_rounded,
              direction: Direction.right,
              onPressed: onDirectionChanged,
            ),
          ],
        ),
      ],
    );
  }
}

class _DirectionButton extends StatelessWidget {
  const _DirectionButton({
    required this.icon,
    required this.direction,
    required this.onPressed,
  });

  final IconData icon;
  final Direction direction;
  final bool Function(Direction direction) onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: FilledButton(
        onPressed: () => onPressed(direction),
        style: FilledButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: AppColors.navySurface,
          foregroundColor: AppColors.cyan,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Icon(icon, size: 34),
      ),
    );
  }
}

class _ArenaPainter extends CustomPainter {
  const _ArenaPainter({required this.state});

  final GameState state;

  @override
  void paint(Canvas canvas, Size size) {
    final cellWidth = size.width / 20;
    final cellHeight = size.height / 20;

    final backgroundPaint = Paint()..color = const Color(0xFF091D30);
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    final gridPaint = Paint()
      ..color = AppColors.cyan.withValues(alpha: 0.055)
      ..strokeWidth = 1;
    for (var index = 0; index <= 20; index++) {
      final x = index * cellWidth;
      final y = index * cellHeight;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final foodCenter = Offset(
      (state.food.x + 0.5) * cellWidth,
      (state.food.y + 0.5) * cellHeight,
    );
    final foodRadius = (cellWidth < cellHeight ? cellWidth : cellHeight) * 0.28;
    canvas.drawCircle(foodCenter, foodRadius, Paint()..color = AppColors.cyan);

    for (var index = state.snake.length - 1; index >= 0; index--) {
      final position = state.snake[index];
      final rect = Rect.fromLTWH(
        position.x * cellWidth + 2,
        position.y * cellHeight + 2,
        cellWidth - 4,
        cellHeight - 4,
      );
      final paint = Paint()
        ..color = index == 0
            ? AppColors.cyan
            : AppColors.emerald.withValues(alpha: 0.9);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cellWidth * 0.28)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ArenaPainter oldDelegate) {
    return oldDelegate.state != state;
  }
}
