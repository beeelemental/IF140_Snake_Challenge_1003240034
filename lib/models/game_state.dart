import '../game/direction.dart';

enum GameStatus { playing, paused, gameOver }

class GridPosition {
  const GridPosition(this.x, this.y);

  final int x;
  final int y;

  @override
  bool operator ==(Object other) =>
      other is GridPosition && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'GridPosition($x, $y)';
}

class GameState {
  GameState({
    required List<GridPosition> snake,
    required this.food,
    required this.direction,
    required this.score,
    required this.foodEaten,
    required this.status,
  }) : snake = List.unmodifiable(snake);

  final List<GridPosition> snake;
  final GridPosition food;
  final Direction direction;
  final int score;
  final int foodEaten;
  final GameStatus status;

  GameState copyWith({
    List<GridPosition>? snake,
    GridPosition? food,
    Direction? direction,
    int? score,
    int? foodEaten,
    GameStatus? status,
  }) {
    return GameState(
      snake: snake ?? this.snake,
      food: food ?? this.food,
      direction: direction ?? this.direction,
      score: score ?? this.score,
      foodEaten: foodEaten ?? this.foodEaten,
      status: status ?? this.status,
    );
  }
}
