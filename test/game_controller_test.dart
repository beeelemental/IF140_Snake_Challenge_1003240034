import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:snake_challenge/game/direction.dart';
import 'package:snake_challenge/game/game_controller.dart';
import 'package:snake_challenge/models/difficulty.dart';
import 'package:snake_challenge/models/game_state.dart';

void main() {
  group('Difficulty configuration', () {
    test('defines required intervals and score multipliers', () {
      expect(
        Difficulty.easy.movementInterval,
        const Duration(milliseconds: 350),
      );
      expect(Difficulty.easy.scoreMultiplier, 1.0);
      expect(Difficulty.easy.scoreMultiplierText, '1.0x');

      expect(
        Difficulty.medium.movementInterval,
        const Duration(milliseconds: 250),
      );
      expect(Difficulty.medium.scoreMultiplier, 1.25);
      expect(Difficulty.medium.scoreMultiplierText, '1.25x');

      expect(
        Difficulty.hard.movementInterval,
        const Duration(milliseconds: 150),
      );
      expect(Difficulty.hard.scoreMultiplier, 1.5);
      expect(Difficulty.hard.scoreMultiplierText, '1.5x');
    });
  });

  test('snake moves one grid cell per tick', () {
    final controller = _controller(
      initialSnake: const [
        GridPosition(5, 5),
        GridPosition(4, 5),
        GridPosition(3, 5),
      ],
      initialFood: const GridPosition(15, 15),
    );

    controller.tick();

    expect(controller.state.snake.first, const GridPosition(6, 5));
    expect(controller.state.snake, [
      const GridPosition(6, 5),
      const GridPosition(5, 5),
      const GridPosition(4, 5),
    ]);
    controller.dispose();
  });

  test('food consumption grows snake and adds Easy points', () {
    final controller = _controller(
      initialSnake: const [
        GridPosition(5, 5),
        GridPosition(4, 5),
        GridPosition(3, 5),
      ],
      initialFood: const GridPosition(6, 5),
    );

    controller.tick();

    expect(controller.state.snake.length, 4);
    expect(controller.state.score, 10);
    expect(controller.state.food, isNot(const GridPosition(6, 5)));
    controller.dispose();
  });

  test('Medium cumulative score follows the required rounding formula', () {
    final controller = _controller(
      difficulty: Difficulty.medium,
      initialSnake: const [
        GridPosition(5, 5),
        GridPosition(4, 5),
        GridPosition(3, 5),
      ],
      initialFood: const GridPosition(6, 5),
    );

    controller.tick();

    expect(Difficulty.medium.calculateScore(1), 13);
    expect(Difficulty.medium.calculateScore(2), 25);
    expect(Difficulty.medium.calculateScore(3), 38);
    expect(Difficulty.medium.calculateScore(4), 50);
    expect(controller.state.score, 13);
    controller.dispose();
  });

  test('Hard food adds 15 points', () {
    final controller = _controller(
      difficulty: Difficulty.hard,
      initialSnake: const [
        GridPosition(5, 5),
        GridPosition(4, 5),
        GridPosition(3, 5),
      ],
      initialFood: const GridPosition(6, 5),
    );

    controller.tick();

    expect(controller.state.score, 15);
    controller.dispose();
  });

  test('wall collision ends the game', () {
    final controller = _controller(
      initialSnake: const [
        GridPosition(0, 0),
        GridPosition(0, 1),
        GridPosition(0, 2),
      ],
      initialDirection: Direction.left,
      initialFood: const GridPosition(15, 15),
    );

    controller.tick();

    expect(controller.state.status, GameStatus.gameOver);
    expect(controller.isTimerActive, isFalse);
    controller.dispose();
  });

  test('self collision ends the game', () {
    final controller = _controller(
      initialSnake: const [
        GridPosition(3, 3),
        GridPosition(3, 4),
        GridPosition(4, 4),
        GridPosition(4, 3),
      ],
      initialFood: const GridPosition(15, 15),
    );

    expect(controller.changeDirection(Direction.down), isTrue);
    controller.tick();

    expect(controller.state.status, GameStatus.gameOver);
    controller.dispose();
  });

  test('immediate 180-degree turn is rejected', () {
    final controller = _controller(
      initialSnake: const [
        GridPosition(5, 5),
        GridPosition(4, 5),
        GridPosition(3, 5),
      ],
      initialFood: const GridPosition(15, 15),
    );

    expect(controller.changeDirection(Direction.left), isFalse);
    controller.tick();

    expect(controller.state.direction, Direction.right);
    expect(controller.state.snake.first, const GridPosition(6, 5));
    controller.dispose();
  });

  test('only one direction change is accepted per tick', () {
    final controller = _controller(
      initialSnake: const [
        GridPosition(5, 5),
        GridPosition(4, 5),
        GridPosition(3, 5),
      ],
      initialFood: const GridPosition(15, 15),
    );

    expect(controller.changeDirection(Direction.up), isTrue);
    expect(controller.changeDirection(Direction.down), isFalse);
    controller.tick();

    expect(controller.state.direction, Direction.up);
    expect(controller.state.snake.first, const GridPosition(5, 4));
    controller.dispose();
  });

  test('pause and resume stop and restart movement', () {
    final controller = _controller(
      initialSnake: const [
        GridPosition(5, 5),
        GridPosition(4, 5),
        GridPosition(3, 5),
      ],
      initialFood: const GridPosition(15, 15),
    );

    controller.start();
    expect(controller.isTimerActive, isTrue);

    controller.pause();
    expect(controller.state.status, GameStatus.paused);
    expect(controller.isTimerActive, isFalse);

    controller.resume();
    expect(controller.state.status, GameStatus.playing);
    expect(controller.isTimerActive, isTrue);
    controller.dispose();
  });

  test('restart resets the game and starts movement', () {
    final controller = _controller(
      initialSnake: const [
        GridPosition(5, 5),
        GridPosition(4, 5),
        GridPosition(3, 5),
      ],
      initialFood: const GridPosition(15, 15),
    );

    controller.tick();
    controller.restart();

    expect(controller.state.snake, [
      const GridPosition(5, 5),
      const GridPosition(4, 5),
      const GridPosition(3, 5),
    ]);
    expect(controller.state.direction, Direction.right);
    expect(controller.state.score, 0);
    expect(controller.state.status, GameStatus.playing);
    expect(controller.isTimerActive, isTrue);
    controller.dispose();
  });
}

GameController _controller({
  Difficulty difficulty = Difficulty.easy,
  required List<GridPosition> initialSnake,
  required GridPosition initialFood,
  Direction initialDirection = Direction.right,
}) {
  return GameController(
    difficulty: difficulty,
    random: Random(1),
    initialSnake: initialSnake,
    initialFood: initialFood,
    initialDirection: initialDirection,
  );
}
