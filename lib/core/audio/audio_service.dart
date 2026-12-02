import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Sound effect ids (files: assets/audio/sfx/<id>.wav).
enum Sfx {
  tap,
  letter1,
  letter2,
  letter3,
  letter4,
  letter5,
  letter6,
  letter7,
  letter8,
  deselect,
  wordSuccess,
  bonusWord,
  invalid,
  already,
  shuffle,
  hint,
  hammer,
  star,
  coin,
  levelComplete,
  phaseUnlock,
  chestOpen,
  bird,
  whoosh,
  popup,
}

/// BGM loop + small round-robin SFX pool. Fails silently if audio is unavailable
/// (e.g. web autoplay restrictions or missing files during development).
class AudioService {
  AudioService();

  static const _poolSize = 4;
  static final _sfxContext = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();
  final Map<Sfx, List<AudioPlayer>> _pool = {};
  final Map<Sfx, int> _next = {};
  AudioPlayer? _bgm;
  bool sfxEnabled = true;
  bool musicEnabled = true;
  bool hapticsEnabled = true;
  bool _bgmStarted = false;
  bool _paused = false;
  int _track = 0;

  /// SFX never request audio focus, so they layer on top of the music.
  static final _sfxContext = AudioContext(
    android: const AudioContextAndroid(contentType: AndroidContentType.sonification, usageType: AndroidUsageType.game, audioFocus: AndroidAudioFocus.none),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient, options: const {AVAudioSessionOptions.mixWithOthers}),
  );

  static String _file(Sfx s) {
    switch (s) {
      case Sfx.letter1:
      case Sfx.letter2:
      case Sfx.letter3:
      case Sfx.letter4:
      case Sfx.letter5:
      case Sfx.letter6:
      case Sfx.letter7:
      case Sfx.letter8:
        return 'audio/sfx/letter_${s.index - Sfx.letter1.index + 1}.wav';
      default:
        final name = s.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');
        return 'audio/sfx/$name.wav';
    }
  }

  Future<void> init() async {
    try {
      // Mix all our players together: without this, every SFX requests Android
      // audio focus and the background music stops.
      if (!kIsWeb) {
        await AudioPlayer.global.setAudioContext(AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build());
      }
    } catch (e) {
      debugPrint('Audio context failed: $e');
    }
    try {
      AudioCache.instance.prefix = 'assets/';
      await AudioCache.instance.loadAll([for (final s in Sfx.values) _file(s)]);
    } catch (e) {
      debugPrint('Audio preload failed: $e');
    }
  }

  void play(Sfx s, {double volume = 0.55}) {
    if (!sfxEnabled) return;
    unawaited(_play(s, volume));
  }

  Future<void> _play(Sfx s, double volume) async {
    try {
      final list = _pool.putIfAbsent(s, () => []);
      final i = _next[s] ?? 0;
      _next[s] = (i + 1) % _poolSize;
      if (list.length <= i) {
        final p = AudioPlayer();
        await p.setReleaseMode(ReleaseMode.stop);
        // Sound effects must not take audio focus: on Android that silences the music.
        await p.setAudioContext(_sfxContext);
        if (!kIsWeb) await p.setPlayerMode(PlayerMode.lowLatency);
        list.add(p);
      }
      final p = list[i];
      await p.stop();
      await p.play(AssetSource(_file(s)), volume: volume);
    } catch (_) {}
  }

  /// Ascending pentatonic note for the n-th selected wheel letter (1-based).
  void letterNote(int n) => play(Sfx.values[Sfx.letter1.index + (n - 1).clamp(0, 7)], volume: 0.3);

  void haptic([HapticKind kind = HapticKind.selection]) {
    if (!hapticsEnabled || kIsWeb) return;
    switch (kind) {
      case HapticKind.selection:
        HapticFeedback.selectionClick();
      case HapticKind.light:
        HapticFeedback.lightImpact();
      case HapticKind.medium:
        HapticFeedback.mediumImpact();
      case HapticKind.heavy:
        HapticFeedback.heavyImpact();
    }
  }

  Future<void> startMusic() async {
    if (!musicEnabled || _bgmStarted) return;
    _bgmStarted = true;
    try {
      _bgm ??= AudioPlayer();
      await _bgm!.setReleaseMode(ReleaseMode.loop);
      await _bgm!.play(AssetSource('audio/bgm/ambient_${_track + 1}.mp3'), volume: 0.4);
    } catch (e) {
      _bgmStarted = false;
    }
  }

  Future<void> switchTrack(int phaseOrder) async {
    final t = (phaseOrder - 1) ~/ 6 % 2;
    if (t == _track) return;
    _track = t;
    if (_bgmStarted) {
      await stopMusic();
      await startMusic();
    }
  }

  Future<void> stopMusic() async {
    _bgmStarted = false;
    try {
      await _bgm?.stop();
    } catch (_) {}
  }

  Future<void> setMusic(bool on) async {
    musicEnabled = on;
    if (on) {
      await startMusic();
    } else {
      await stopMusic();
    }
  }

  Future<void> pauseAll() async {
    _paused = true;
    try {
      await _bgm?.pause();
    } catch (_) {}
  }

  Future<void> resumeAll() async {
    if (!_paused) return;
    _paused = false;
    if (musicEnabled && _bgmStarted) {
      try {
        await _bgm?.resume();
      } catch (_) {}
    }
  }
}

enum HapticKind { selection, light, medium, heavy }
