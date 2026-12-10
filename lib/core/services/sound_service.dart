import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum SoundCue { click, chime }

abstract interface class SoundService {
  Future<void> init();
  void play(SoundCue cue);
  Future<void> dispose();
}

/// Plays bundled, offline sound assets. Audio mixes with other apps and
/// respects the iOS silent switch so counting never interrupts music or calls.
class AudioSoundService implements SoundService {
  AudioPool? _clickPool;
  AudioPool? _chimePool;
  Future<void>? _initializing;

  @override
  Future<void> init() => _initializing ??= _load();

  Future<void> _load() async {
    try {
      // Audio session configuration and the low-latency player only exist on
      // Android and iOS. Browsers play through the standard HTML audio
      // backend, and only start audio after a user gesture (the first count).
      final context = kIsWeb
          ? null
          : AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers, respectSilence: true).build();
      if (context != null) await AudioPlayer.global.setAudioContext(context);
      _clickPool = await AudioPool.create(
        source: AssetSource('sounds/bead_click.wav'),
        maxPlayers: 4,
        minPlayers: 2,
        audioContext: context,
        playerMode: kIsWeb ? PlayerMode.mediaPlayer : PlayerMode.lowLatency,
      );
      _chimePool = await AudioPool.create(
        source: AssetSource('sounds/round_chime.wav'),
        maxPlayers: 2,
        audioContext: context,
      );
    } catch (error, stack) {
      // Sound is a nicety; never let an audio backend failure break counting.
      debugPrint('Sound unavailable: $error\n$stack');
    }
  }

  @override
  void play(SoundCue cue) {
    final pool = switch (cue) {
      SoundCue.click => _clickPool,
      SoundCue.chime => _chimePool,
    };
    if (pool == null) {
      init();
      return;
    }
    pool.start(volume: cue == SoundCue.click ? 0.55 : 0.45).catchError((Object e) {
      debugPrint('Sound playback failed: $e');
      return () async {};
    });
  }

  @override
  Future<void> dispose() async {
    await _clickPool?.dispose();
    await _chimePool?.dispose();
  }
}

/// Used in tests and on platforms without audio support.
class SilentSoundService implements SoundService {
  const SilentSoundService();

  @override
  Future<void> init() async {}

  @override
  void play(SoundCue cue) {}

  @override
  Future<void> dispose() async {}
}
