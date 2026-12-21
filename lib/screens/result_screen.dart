import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';
import '../models/difficulty.dart';
import '../models/leaderboard_entry.dart';
import '../services/leaderboard_service.dart';
import 'gameplay_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.score,
    required this.difficulty,
    required this.foodsEaten,
    required this.saveId,
  });

  final int score;
  final Difficulty difficulty;
  final int foodsEaten;
  final String saveId;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _saveInProgress = false;
  bool _scoreSaved = false;
  bool _playAgainNavigationStarted = false;
  bool _mainMenuNavigationStarted = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveScore() async {
    if (_saveInProgress || _scoreSaved) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _saveInProgress = true);
    final entry = LeaderboardEntry(
      id: widget.saveId,
      playerName: _nameController.text.trim(),
      score: widget.score,
      difficulty: widget.difficulty,
      dateTime: DateTime.now(),
    );

    try {
      await LeaderboardService.instance.saveEntry(entry);
      if (!mounted) {
        return;
      }
      setState(() {
        _saveInProgress = false;
        _scoreSaved = true;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Skor berhasil disimpan')));
    } on Object catch (exception, stackTrace) {
      debugPrint('LEADERBOARD_SAVE_ERROR: $exception');
      debugPrint('LEADERBOARD_SAVE_STACK: $stackTrace');
      if (mounted) {
        setState(() => _saveInProgress = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Gagal menyimpan skor')));
      }
    }
  }

  void _playAgain() {
    if (_playAgainNavigationStarted) {
      return;
    }
    _playAgainNavigationStarted = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameplayScreen(difficulty: widget.difficulty),
      ),
    );
  }

  void _returnToMainMenu() {
    if (_mainMenuNavigationStarted) {
      return;
    }
    _mainMenuNavigationStarted = true;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final achievement = _achievementSummary();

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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.emerald,
                        size: 72,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'HASIL PERMAINAN',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.navySurface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.cyan.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'SKOR AKHIR',
                              style: TextStyle(
                                color: AppColors.softGray,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${widget.score}',
                              style: const TextStyle(
                                color: AppColors.emerald,
                                fontSize: 52,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              '${widget.difficulty.displayName} • '
                              '${widget.foodsEaten} makanan',
                              style: const TextStyle(
                                color: AppColors.cyan,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              achievement,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.softGray,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Form(
                        key: _formKey,
                        child: TextFormField(
                          controller: _nameController,
                          enabled: !_scoreSaved,
                          maxLength: 12,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(12),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Nama Pemain',
                            hintText: '2-12 karakter',
                            filled: true,
                            fillColor: AppColors.navySurface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: AppColors.cyan.withValues(alpha: 0.2),
                              ),
                            ),
                          ),
                          validator: (value) {
                            final name = value?.trim() ?? '';
                            if (name.length < 2) {
                              return 'Nama minimal 2 karakter';
                            }
                            if (name.length > 12) {
                              return 'Nama maksimal 12 karakter';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: _saveInProgress || _scoreSaved
                            ? null
                            : _saveScore,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                          backgroundColor: AppColors.emerald,
                          foregroundColor: AppColors.deepNavy,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          _scoreSaved ? 'Skor Tersimpan' : 'Simpan Skor',
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _playAgain,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                          foregroundColor: AppColors.cyan,
                          side: const BorderSide(color: AppColors.cyan),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Main Lagi'),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _returnToMainMenu,
                        child: const Text('Menu Utama'),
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

  String _achievementSummary() {
    if (widget.foodsEaten >= 10) {
      return 'Pertunjukan luar biasa! Kamu menaklukkan '
          '${widget.foodsEaten} makanan.';
    }
    if (widget.foodsEaten >= 5) {
      return 'Performa solid! Kamu tumbuh dengan '
          '${widget.foodsEaten} makanan.';
    }
    if (widget.foodsEaten > 0) {
      return 'Permainan bagus! Kamu mengumpulkan '
          '${widget.foodsEaten} makanan.';
    }
    return 'Kamu siap bertarung. Coba lagi dan raih skor lebih tinggi!';
  }
}
