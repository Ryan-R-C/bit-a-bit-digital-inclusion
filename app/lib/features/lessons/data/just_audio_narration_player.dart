import 'dart:async';

import 'package:data/data.dart';
import 'package:just_audio/just_audio.dart';

import 'narration_file_io.dart'
    if (dart.library.js_interop) 'narration_file_web.dart';
import 'narration_player.dart';

/// [NarrationPlayer] with just_audio. On Android it plays the file of the
/// module; on the web, the bytes kept in IndexedDB as a data URI. Neither
/// needs just_audio's local proxy.
final class JustAudioNarrationPlayer implements NarrationPlayer {
  JustAudioNarrationPlayer(this._blobs);

  final BlobStore _blobs;
  final _player = AudioPlayer();

  @override
  Stream<NarrationStatus> get status => _player.playerStateStream
      .map(
        (state) => switch (state.processingState) {
          ProcessingState.completed => NarrationStatus.completed,
          ProcessingState.idle ||
          ProcessingState.loading ||
          ProcessingState.buffering => NarrationStatus.loading,
          ProcessingState.ready =>
            state.playing ? NarrationStatus.playing : NarrationStatus.paused,
        },
      )
      .distinct();

  @override
  Stream<Duration> get position => _player.positionStream;

  @override
  Future<void> open(String key) async {
    final path = narrationFilePath(_blobs, key);
    if (path != null) {
      await _player.setFilePath(path);
      return;
    }
    final bytes = await _blobs.read(key);
    if (bytes == null) throw StateError('No narration file at $key.');
    await _player.setAudioSource(
      AudioSource.uri(Uri.dataFromBytes(bytes, mimeType: 'audio/mpeg')),
    );
  }

  @override
  Future<void> play() async {
    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero);
    }
    // just_audio's play() completes only when playback stops.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> dispose() => _player.dispose();
}
