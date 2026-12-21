import 'dart:async';
import 'dart:math';

import '../models/difficulty.dart';
import '../models/game_state.dart';
import 'direction.dart';

typedef GameStateCallback = void Function(GameState state);

class GameController {
  GameController({
    required this.difficulty,
    this.columns = 20,
    this.rows = 20,
    Random? random,
    List<GridPosition>? initialSnake,
    GridPosition? initialFood,
    Direction initialDirection = Direction.right,
    this.onStateChanged,
  }) : _random = random ?? Random(),
       _initialSnake = List.unmodifiable(
         initialSnake ??
             const [
               GridPosition(10, 10),
               GridPosition(9, 10),
               GridPosition(8, 10),
             ],
       ),
       _initialFood = initialFood,
       _initialDirection = initialDirection {
    assert(columns > 0 && rows > 0);
    assert(_initialSnake.isNotEmpty);
    assert(
      _initialSnake.every(
        (position) =>
            position.x >= 0 &&
            position.x < columns &&
            position.y >= 0 &&
            position.y < rows,
      ),
    );

    final food = initialFood ?? _generateFood(_initialSnake);
    assert(!_initialSnake.contains(food));
    _state = GameState(
      snake: _initialSnake,
      food: food,
      direction: initialDirection,
      score: 0,
      foodEaten: 0,
      status: GameStatus.playing,
    );
  }

  final Difficulty difficulty;
  final int columns;
  final int rows;
  final Random _random;
  final List<GridPosition> _initialSnake;
  final GridPosition? _initialFood;
  final Direction _initialDirection;
  final GameStateCallback? onStateChanged;

  Timer? _timer;
  Direction? _pendingDirection;
  bool _turnConsumedForTick = false;
  late GameState _state;

  GameState get state => _state;
  bool get isTimerActive => _timer?.isActive ?? false;

  void start() {
    if (_timer?.isActive ?? false) {
      return;
    }

    _timer = Timer.periodic(difficulty.movementInterval, (_) => tick());
  }

  void pause() {
    if (_state.status != GameStatus.playing) {
      return;
    }

    _timer?.cancel();
    _timer = null;
    _state = _state.copyWith(status: GameStatus.paused);
    _notify();
  }

  void resume() {
    if (_state.status != GameStatus.paused) {
      return;
    }

    _state = _state.copyWith(status: GameStatus.playing);
    _notify();
    start();
  }

  void restart() {
    _timer?.cancel();
    _timer = null;
    _pendingDirection = null;
    _turnConsumedForTick = false;

    final food = _initialFood ?? _generateFood(_initialSnake);
    assert(!_initialSnake.contains(food));
    _state = GameState(
      snake: _initialSnake,
      food: food,
      direction: _initialDirection,
      score: 0,
      foodEaten: 0,
      status: GameStatus.playing,
    );
    _notify();
    start();
  }

  bool changeDirection(Direction direction) {
    if (_state.status != GameStatus.playing ||
        _turnConsumedForTick ||
        direction == _state.direction ||
        direction.isOppositeOf(_state.direction)) {
      return false;
    }

    _pendingDirection = direction;
    _turnConsumedForTick = true;
    return true;
  }

  void tick() {
    if (_state.status != GameStatus.playing) {
      return;
    }

    _turnConsumedForTick = false;
    final direction = _pendingDirection ?? _state.direction;
    _pendingDirection = null;
    final head = _state.snake.first;
    final nextHead = switch (direction) {
      Direction.up => GridPosition(head.x, head.y - 1),
      Direction.down => GridPosition(head.x, head.y + 1),
      Direction.left => GridPosition(head.x - 1, head.y),
      Direction.right => GridPosition(head.x + 1, head.y),
    };

    if (_isWallCollision(nextHead)) {
      _setGameOver();
      return;
    }

    final isEating = nextHead == _state.food;
    final collisionBody = isEating
        ? _state.snake
        : _state.snake.take(_state.snake.length - 1);
    if (collisionBody.contains(nextHead)) {
      _setGameOver();
      return;
    }

    final updatedSnake = <GridPosition>[nextHead, ..._state.snake];
    if (!isEating) {
      updatedSnake.removeLast();
    }

    if (isEating) {
      final food = _generateFood(updatedSnake);
      final foodEaten = _state.foodEaten + 1;
      _state = _state.copyWith(
        snake: updatedSnake,
        food: food,
        direction: direction,
        score: difficulty.calculateScore(foodEaten),
        foodEaten: foodEaten,
      );
    } else {
      _state = _state.copyWith(snake: updatedSnake, direction: direction);
    }
    _notify();
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }

  void _setGameOver() {
    _timer?.cancel();
    _timer = null;
    _state = _state.copyWith(status: GameStatus.gameOver);
    _notify();
  }

  bool _isWallCollision(GridPosition position) {
    return position.x < 0 ||
        position.x >= columns ||
        position.y < 0 ||
        position.y >= rows;
  }

  GridPosition _generateFood(List<GridPosition> snake) {
    final occupied = snake.toSet();
    final available = <GridPosition>[];

    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < columns; x++) {
        final position = GridPosition(x, y);
        if (!occupied.contains(position)) {
          available.add(position);
        }
      }
    }

    if (available.isEmpty) {
      throw StateError('No unoccupied grid cell remains for food.');
    }
    return available[_random.nextInt(available.length)];
  }

  void _notify() {
    onStateChanged?.call(_state);
  }
}
