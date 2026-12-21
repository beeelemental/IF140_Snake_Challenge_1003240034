import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snake_challenge/models/difficulty.dart';
import 'package:snake_challenge/models/leaderboard_entry.dart';
import 'package:snake_challenge/services/leaderboard_service.dart';

void main() {
  test('leaderboard saves and persists entries', () async {
    SharedPreferences.setMockInitialValues({});
    final service = LeaderboardService(
      preferencesLoader: SharedPreferences.getInstance,
    );
    final entry = _entry(id: 'one', score: 80);

    await service.saveEntry(entry);
    final reloaded = LeaderboardService(
      preferencesLoader: SharedPreferences.getInstance,
    );

    expect(await reloaded.loadEntries(), [entry]);
  });

  test('leaderboard sorts descending and keeps Top 10', () async {
    SharedPreferences.setMockInitialValues({});
    final service = LeaderboardService(
      preferencesLoader: SharedPreferences.getInstance,
    );

    for (var index = 0; index < 12; index++) {
      await service.saveEntry(_entry(id: '$index', score: index * 10));
    }

    final entries = await service.loadEntries();

    expect(entries.length, LeaderboardService.maxEntries);
    expect(entries.first.score, 110);
    expect(entries.last.score, 20);
  });

  test('duplicate save id is prevented', () async {
    SharedPreferences.setMockInitialValues({});
    final service = LeaderboardService(
      preferencesLoader: SharedPreferences.getInstance,
    );
    final entry = _entry(id: 'duplicate', score: 40);

    await service.saveEntry(entry);
    await service.saveEntry(entry);

    expect(await service.loadEntries(), [entry]);
  });

  test('invalid stored data is handled safely', () async {
    SharedPreferences.setMockInitialValues({
      'leaderboard.entries': 'not valid json',
    });
    final service = LeaderboardService(
      preferencesLoader: SharedPreferences.getInstance,
    );

    expect(await service.loadEntries(), isEmpty);
  });

  test('clear removes persisted entries', () async {
    SharedPreferences.setMockInitialValues({});
    final service = LeaderboardService(
      preferencesLoader: SharedPreferences.getInstance,
    );
    await service.saveEntry(_entry(id: 'clear', score: 50));

    await service.clear();

    expect(await service.loadEntries(), isEmpty);
  });
}

LeaderboardEntry _entry({required String id, required int score}) {
  return LeaderboardEntry(
    id: id,
    playerName: 'Player',
    score: score,
    difficulty: Difficulty.easy,
    dateTime: DateTime(2026, 1, 1),
  );
}
