import 'package:flutter/material.dart';

abstract final class AppColors {
  static const deepNavy = Color(0xFF071A2F);
  static const navySurface = Color(0xFF102A43);
  static const emerald = Color(0xFF39D98A);
  static const cyan = Color(0xFF35C9FF);
  static const white = Color(0xFFFFFFFF);
  static const softGray = Color(0xFFB8C7D9);
}

ThemeData buildSnakeChallengeTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.deepNavy,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.emerald,
      secondary: AppColors.cyan,
      surface: AppColors.navySurface,
      onPrimary: AppColors.deepNavy,
      onSecondary: AppColors.deepNavy,
      onSurface: AppColors.white,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
      ),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
      bodyMedium: TextStyle(fontSize: 15),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.navySurface,
      contentTextStyle: TextStyle(
        color: AppColors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

class SnakeLogo extends StatelessWidget {
  const SnakeLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SnakeLogoPainter()),
    );
  }
}

class _SnakeLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 136;
    canvas.scale(scale);

    final path = Path()
      ..moveTo(18, 70)
      ..cubicTo(18, 46, 38, 40, 55, 55)
      ..cubicTo(68, 67, 83, 69, 83, 49)
      ..cubicTo(83, 31, 98, 25, 110, 36);

    final glowPaint = Paint()
      ..color = AppColors.emerald.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawPath(path, glowPaint);

    final snakePaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.emerald, AppColors.cyan],
      ).createShader(const Rect.fromLTWH(18, 24, 92, 48))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, snakePaint);

    final highlightPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, highlightPaint);

    final headPaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.emerald, AppColors.cyan],
      ).createShader(const Rect.fromLTWH(96, 22, 30, 30));
    canvas.drawCircle(const Offset(110, 36), 16, headPaint);

    final eyePaint = Paint()..color = AppColors.deepNavy;
    canvas.drawCircle(const Offset(105, 31), 2.6, eyePaint);
    canvas.drawCircle(const Offset(114, 31), 2.6, eyePaint);

    final tonguePaint = Paint()
      ..color = AppColors.cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(124, 37), const Offset(130, 37), tonguePaint);
    canvas.drawLine(const Offset(130, 37), const Offset(134, 33), tonguePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
