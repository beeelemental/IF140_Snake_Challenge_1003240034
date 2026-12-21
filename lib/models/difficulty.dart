enum Difficulty {
  easy(
    displayName: 'EASY',
    movementInterval: Duration(milliseconds: 350),
    scoreMultiplier: 1.0,
    basePointsPerFood: 10,
  ),
  medium(
    displayName: 'MEDIUM',
    movementInterval: Duration(milliseconds: 250),
    scoreMultiplier: 1.25,
    basePointsPerFood: 12.5,
  ),
  hard(
    displayName: 'HARD',
    movementInterval: Duration(milliseconds: 150),
    scoreMultiplier: 1.5,
    basePointsPerFood: 15,
  );

  const Difficulty({
    required this.displayName,
    required this.movementInterval,
    required this.scoreMultiplier,
    required this.basePointsPerFood,
  });

  final String displayName;
  final Duration movementInterval;
  final double scoreMultiplier;
  final double basePointsPerFood;

  int calculateScore(int foodEaten) {
    return (foodEaten * 10 * scoreMultiplier).round();
  }

  String get scoreMultiplierText =>
      '${scoreMultiplier.toStringAsFixed(scoreMultiplier == 1.25 ? 2 : 1)}x';
}
