enum Direction { up, down, left, right }

Direction? directionForSwipe(double deltaX, double deltaY) {
  if (deltaX == 0 && deltaY == 0) {
    return null;
  }

  if (deltaX.abs() >= deltaY.abs()) {
    return deltaX > 0 ? Direction.right : Direction.left;
  }
  return deltaY > 0 ? Direction.down : Direction.up;
}

extension DirectionExtension on Direction {
  bool isOppositeOf(Direction other) {
    return (this == Direction.up && other == Direction.down) ||
        (this == Direction.down && other == Direction.up) ||
        (this == Direction.left && other == Direction.right) ||
        (this == Direction.right && other == Direction.left);
  }
}
