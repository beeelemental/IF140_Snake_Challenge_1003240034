import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/leaderboard_entry.dart';

class LeaderboardService {
  LeaderboardService({Future<SharedPreferences> Function()? preferencesLoader})
    : _preferencesLoader = preferencesLoader ?? SharedPreferences.getInstance;

  static final LeaderboardService instance = LeaderboardService();

  static const _storageKey = 'leaderboard.entries';
  static const maxEntries = 10;

  final Future<SharedPreferences> Function() _preferencesLoader;

  Future<List<LeaderboardEntry>> loadEntries() async {
    final preferences = await _preferencesLoader();
    final storedValue = preferences.getString(_storageKey);
    if (storedValue == null) {
      return [];
    }

    try {
      final decoded = jsonDecode(storedValue);
      if (decoded is! List) {
        return [];
      }

      final entries = decoded
          .map(LeaderboardEntry.tryFromJson)
          .whereType<LeaderboardEntry>()
          .toList();
      entries.sort(_compareEntries);
      return entries.take(maxEntries).toList();
    } on FormatException {
      return [];
    }
  }

  Future<List<LeaderboardEntry>> saveEntry(LeaderboardEntry entry) async {
    final entries = await loadEntries();
    if (entries.any((existing) => existing.id == entry.id)) {
      return entries;
    }

    entries.add(entry);
    entries.sort(_compareEntries);
    final topEntries = entries.take(maxEntries).toList();
    final preferences = await _preferencesLoader();
    await preferences.setString(
      _storageKey,
      jsonEncode(topEntries.map((item) => item.toJson()).toList()),
    );
    return topEntries;
  }

  Future<void> clear() async {
    final preferences = await _preferencesLoader();
    await preferences.remove(_storageKey);
  }

  int _compareEntries(LeaderboardEntry a, LeaderboardEntry b) {
    final scoreComparison = b.score.compareTo(a.score);
    if (scoreComparison != 0) {
      return scoreComparison;
    }
    return b.dateTime.compareTo(a.dateTime);
  }
}
