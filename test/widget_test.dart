import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:snake_challenge/app.dart';
import 'package:snake_challenge/app_theme.dart';
import 'package:snake_challenge/models/difficulty.dart';
import 'package:snake_challenge/models/leaderboard_entry.dart';
import 'package:snake_challenge/screens/gameplay_screen.dart';
import 'package:snake_challenge/screens/leaderboard_screen.dart';
import 'package:snake_challenge/screens/result_screen.dart';
import 'package:snake_challenge/services/leaderboard_service.dart';

void main() {
  testWidgets('Splash navigates to main menu', (WidgetTester tester) async {
    await tester.pumpWidget(const SnakeChallengeApp());

    expect(find.text('SNAKE CHALLENGE'), findsOneWidget);
    expect(find.text('Eat. Grow. Survive.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Eat. Grow. Survive.'), findsOneWidget);
    expect(find.text('Mulai Bermain'), findsOneWidget);
  });

  testWidgets('Main menu buttons show unavailable feature message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SnakeChallengeApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tentang'));
    await tester.pump();

    expect(
      find.text('Fitur akan tersedia pada sesi berikutnya'),
      findsOneWidget,
    );
  });

  testWidgets('Mulai Bermain opens level selection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SnakeChallengeApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mulai Bermain'));
    await tester.pumpAndSettle();

    expect(find.text('PILIH LEVEL'), findsOneWidget);
    expect(find.text('EASY'), findsOneWidget);
    expect(find.text('MEDIUM'), findsOneWidget);
    expect(find.text('HARD'), findsOneWidget);
  });

  testWidgets('Result Screen Play Again opens gameplay', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        theme: buildSnakeChallengeTheme(),
        home: const ResultScreen(
          score: 25,
          difficulty: Difficulty.medium,
          foodsEaten: 2,
          saveId: 'result-test',
        ),
      ),
    );

    final playAgainButton = find.widgetWithText(OutlinedButton, 'Main Lagi');
    await tester.ensureVisible(playAgainButton);
    tester.widget<OutlinedButton>(playAgainButton).onPressed?.call();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(GameplayScreen), findsOneWidget);
  });

  testWidgets('Leaderboard clear requires confirmation', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await LeaderboardService.instance.saveEntry(
      LeaderboardEntry(
        id: 'widget-test',
        playerName: 'Player',
        score: 40,
        difficulty: Difficulty.easy,
        dateTime: DateTime(2026, 1, 1),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildSnakeChallengeTheme(),
        home: const LeaderboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Player'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Leaderboard?'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Player'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada skor tersimpan'), findsOneWidget);
  });
}
