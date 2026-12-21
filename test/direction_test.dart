import 'package:flutter_test/flutter_test.dart';
import 'package:snake_challenge/game/direction.dart';

void main() {
  test('swipe direction uses dominant axis', () {
    expect(directionForSwipe(12, 3), Direction.right);
    expect(directionForSwipe(-12, 3), Direction.left);
    expect(directionForSwipe(3, 12), Direction.down);
    expect(directionForSwipe(3, -12), Direction.up);
  });

  test('zero-length swipe is ignored', () {
    expect(directionForSwipe(0, 0), isNull);
  });
}
