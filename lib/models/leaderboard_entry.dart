import '../models/difficulty.dart';

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.id,
    required this.playerName,
    required this.score,
    required this.difficulty,
    required this.dateTime,
  });

  final String id;
  final String playerName;
  final int score;
  final Difficulty difficulty;
  final DateTime dateTime;

  Map<String, Object> toJson() {
    return {
      'id': id,
      'playerName': playerName,
      'score': score,
      'difficulty': difficulty.name,
      'dateTime': dateTime.toIso8601String(),
    };
  }

  static LeaderboardEntry? tryFromJson(Object? value) {
    if (value is! Map) {
      return null;
    }

    final id = value['id'];
    final playerName = value['playerName'];
    final score = value['score'];
    final difficultyName = value['difficulty'];
    final dateTimeValue = value['dateTime'];

    if (id is! String ||
        id.isEmpty ||
        playerName is! String ||
        playerName.trim().length < 2 ||
        playerName.trim().length > 12 ||
        score is! int ||
        score < 0 ||
        difficultyName is! String ||
        dateTimeValue is! String) {
      return null;
    }

    final difficulty = Difficulty.values
        .where((item) => item.name == difficultyName)
        .firstOrNull;
    final dateTime = DateTime.tryParse(dateTimeValue);
    if (difficulty == null || dateTime == null) {
      return null;
    }

    return LeaderboardEntry(
      id: id,
      playerName: playerName.trim(),
      score: score,
      difficulty: difficulty,
      dateTime: dateTime,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LeaderboardEntry &&
      id == other.id &&
      playerName == other.playerName &&
      score == other.score &&
      difficulty == other.difficulty &&
      dateTime == other.dateTime;

  @override
  int get hashCode => Object.hash(id, playerName, score, difficulty, dateTime);
}
