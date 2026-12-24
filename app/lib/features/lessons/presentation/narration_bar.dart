import 'dart:async';

import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_providers.dart';
import '../data/narration_player.dart';
import 'progress_notifier.dart';

/// The narration speeds, in the order the speed button goes through them.
const narrationSpeeds = [1.0, 1.25, 1.5, 0.75];

/// The narration of a lesson (RN-13): play, pause and speed, without
/// network. Listening to the end earns the narration medal (RN-30). Shows
/// nothing when the narration file is not on the device.
class NarrationBar extends ConsumerStatefulWidget {
  const NarrationBar({
    required this.moduleId,
    required this.lessonId,
    required this.audio,
    super.key,
  });

  final String moduleId;
  final String lessonId;
  final LessonAudio audio;

  @override
  ConsumerState<NarrationBar> createState() => _NarrationBarState();
}

enum _Phase { closed, opening, failed }

class _NarrationBarState extends ConsumerState<NarrationBar> {
  late final Future<String?> _key = ref
      .read(narrationRepositoryProvider.future)
      .then(
        (narrations) =>
            narrations.narrationKey(widget.moduleId, widget.lessonId),
      );

  NarrationPlayer? _player;
  final _subscriptions = <StreamSubscription<Object>>[];
  _Phase _phase = _Phase.closed;
  NarrationStatus? _status;
  Duration _position = Duration.zero;
  int _speed = 0;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<void> _play(String key) async {
    final player = _player;
    if (player != null) return player.play();
    setState(() => _phase = _Phase.opening);
    final opened = (await ref.read(narrationPlayerFactoryProvider.future))();
    _player = opened;
    _subscriptions
      ..add(opened.status.listen(_onStatus))
      ..add(opened.position.listen((p) => setState(() => _position = p)));
    try {
      await opened.open(key);
      await opened.setSpeed(narrationSpeeds[_speed]);
      await opened.play();
      if (mounted) setState(() => _phase = _Phase.closed);
    } on Object {
      if (mounted) setState(() => _phase = _Phase.failed);
    }
  }

  void _onStatus(NarrationStatus status) {
    setState(() => _status = status);
    if (status == NarrationStatus.completed) {
      unawaited(
        ref
            .read(progressProvider.notifier)
            .recordNarrationCompleted(widget.moduleId, widget.lessonId),
      );
    }
  }

  Future<void> _nextSpeed() async {
    setState(() => _speed = (_speed + 1) % narrationSpeeds.length);
    await _player?.setSpeed(narrationSpeeds[_speed]);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _key,
      builder: (context, snapshot) {
        final key = snapshot.data;
        return key == null ? const SizedBox.shrink() : _bar(context, key);
      },
    );
  }

  Widget _bar(BuildContext context, String key) {
    final text = Theme.of(context).textTheme;
    final playing = _status == NarrationStatus.playing;
    final (label, icon) = switch (_status) {
      NarrationStatus.playing => ('Pausar', Icons.pause),
      NarrationStatus.paused => ('Continuar', Icons.play_arrow),
      NarrationStatus.completed => ('Ouvir de novo', Icons.replay),
      _ => ('Ouvir narração', Icons.play_arrow),
    };
    final busy = _phase == _Phase.opening || _status == NarrationStatus.loading;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpaceTokens.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A node of its own, so the heading does not take in the time.
          Semantics(
            header: true,
            container: true,
            child: Text('Narração', style: text.titleMedium),
          ),
          const SizedBox(height: SpaceTokens.xxs),
          Text('${_clock(_position)} de ${_clock(widget.audio.duration)}'),
          const SizedBox(height: SpaceTokens.xs),
          Wrap(
            spacing: SpaceTokens.xs,
            runSpacing: SpaceTokens.xs,
            children: [
              AppButton(
                label: label,
                icon: icon,
                onPressed: busy
                    ? null
                    : playing
                    ? () => unawaited(_player!.pause())
                    : () => unawaited(_play(key)),
              ),
              AppButton(
                label: 'Velocidade: ${_speedText(narrationSpeeds[_speed])}',
                variant: AppButtonVariant.outlined,
                onPressed: () => unawaited(_nextSpeed()),
              ),
            ],
          ),
          if (_status == NarrationStatus.completed) ...[
            const SizedBox(height: SpaceTokens.xs),
            const Text('Você ouviu a narração até o fim.'),
          ],
          if (_phase == _Phase.failed) ...[
            const SizedBox(height: SpaceTokens.xs),
            Semantics(
              liveRegion: true,
              child: const Text('Não foi possível tocar a narração.'),
            ),
          ],
        ],
      ),
    );
  }
}

/// `m:ss`, as on a player.
String _clock(Duration duration) {
  final seconds = duration.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// `1x`, `1,25x`: Brazilian decimal comma, no trailing zeros.
String _speedText(double speed) {
  final text = speed == speed.truncateToDouble()
      ? speed.toInt().toString()
      : speed.toString().replaceAll(RegExp(r'0+$'), '').replaceAll('.', ',');
  return '${text}x';
}
