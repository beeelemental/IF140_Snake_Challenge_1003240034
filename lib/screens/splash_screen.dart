import 'dart:async';

import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'main_menu_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  Timer? _navigationTimer;
  late final AnimationController _animationController;
  late final CurvedAnimation _entranceCurve;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _entranceCurve = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_entranceCurve);
    _scaleAnimation = Tween<double>(
      begin: 0.92,
      end: 1,
    ).animate(_entranceCurve);
    _animationController.forward();
    _navigationTimer = Timer(const Duration(seconds: 2), _openMainMenu);
  }

  void _openMainMenu() {
    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainMenuScreen()),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entranceCurve.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.35),
            radius: 1.15,
            colors: [Color(0xFF123654), AppColors.deepNavy],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SnakeLogo(size: 132),
                          const SizedBox(height: 30),
                          Text(
                            'SNAKE CHALLENGE',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: AppColors.white,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x6639D98A),
                                      blurRadius: 18,
                                    ),
                                  ],
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Eat. Grow. Survive.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppColors.softGray,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          const SizedBox(height: 34),
                          const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              value: 0.72,
                              strokeWidth: 2.5,
                              color: AppColors.cyan,
                              backgroundColor: Color(0xFF21415C),
                            ),
                          ),
                        ],
                      ),
                    ),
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
