import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/player/player_session_snapshot.dart';
import 'package:panghu_music/features/player/position_checkpoint_throttle.dart';

PlayerSessionCheckpoint checkpoint(String trackId, int positionMs) =>
    PlayerSessionCheckpoint(
      trackId: trackId,
      position: Duration(milliseconds: positionMs),
      duration: const Duration(minutes: 4),
    );

void main() {
  test('first checkpoint is always persisted', () {
    final throttle = PositionCheckpointThrottle();
    expect(throttle.shouldPersist(checkpoint('a', 0)), isTrue);
  });

  test('same track within 5s of the last persisted position is skipped', () {
    final throttle = PositionCheckpointThrottle();
    final first = checkpoint('a', 10000);
    expect(throttle.shouldPersist(first), isTrue);
    throttle.markPersisted(first);
    expect(throttle.shouldPersist(checkpoint('a', 12000)), isFalse);
    expect(throttle.shouldPersist(checkpoint('a', 14999)), isFalse);
  });

  test('same track moved 5s or more is persisted', () {
    final throttle = PositionCheckpointThrottle();
    final first = checkpoint('a', 10000);
    throttle.markPersisted(first);
    expect(throttle.shouldPersist(checkpoint('a', 15000)), isTrue);
  });

  test('seeking back 5s or more is persisted', () {
    final throttle = PositionCheckpointThrottle();
    final first = checkpoint('a', 60000);
    throttle.markPersisted(first);
    expect(throttle.shouldPersist(checkpoint('a', 30000)), isTrue);
  });

  test('track change is always persisted even at the same position', () {
    final throttle = PositionCheckpointThrottle();
    throttle.markPersisted(checkpoint('a', 10000));
    expect(throttle.shouldPersist(checkpoint('b', 10000)), isTrue);
  });
}
