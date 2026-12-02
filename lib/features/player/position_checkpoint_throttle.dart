import 'player_session_snapshot.dart';

/// Throttle for the persisted playback-position checkpoint.
///
/// The checkpoint is written through SharedPreferences, and every write
/// rewrites the whole preferences file — the entire JSON file on Windows,
/// the whole XML file on Android. Writing it every 2s for the whole song
/// is the main source of continuous disk writes during playback, so a
/// checkpoint is only persisted when the position actually moved.
class PositionCheckpointThrottle {
  /// Minimum position movement that justifies another disk write.
  static const Duration minPositionDelta = Duration(seconds: 5);

  PlayerSessionCheckpoint? _lastPersisted;

  /// Whether [checkpoint] is worth persisting.
  bool shouldPersist(PlayerSessionCheckpoint checkpoint) {
    final last = _lastPersisted;
    if (last == null) return true;
    if (last.trackId != checkpoint.trackId) return true;
    return (checkpoint.position - last.position).abs() >= minPositionDelta;
  }

  /// Record that [checkpoint] was persisted (queued for write).
  void markPersisted(PlayerSessionCheckpoint checkpoint) {
    _lastPersisted = checkpoint;
  }
}
