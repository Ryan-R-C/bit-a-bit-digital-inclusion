/// What the narration player is doing.
enum NarrationStatus {
  /// Opening or buffering the file.
  loading,

  /// Opened and not playing: before the first play or after a pause.
  paused,

  playing,

  /// Played to the end.
  completed,
}

/// Plays the narration of one lesson from the downloaded module, without
/// network (RN-13). One player per lesson screen.
abstract interface class NarrationPlayer {
  /// Changes of [NarrationStatus], starting after [open].
  Stream<NarrationStatus> get status;

  /// Where the playback is, from the start of the file.
  Stream<Duration> get position;

  /// Opens the narration stored under [key] in the module files.
  Future<void> open(String key);

  /// Plays from where it stopped, or from the start after [completed].
  Future<void> play();

  Future<void> pause();

  /// 1 is the recorded speed.
  Future<void> setSpeed(double speed);

  Future<void> dispose();
}
