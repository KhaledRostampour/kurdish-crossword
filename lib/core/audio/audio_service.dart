import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Sound effect ids (files: `assets/audio/sfx/<id>.wav`).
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

  /// All effects play at this share of their own volume: players found them too loud next to
  /// the music and the spoken pronunciation clips.
  static const sfxScale = 0.3;

  Future<void> _play(Sfx s, double volume) async {
    volume *= sfxScale;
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

  AudioPlayer? _voice;

  /// Plays a pronunciation clip (path under assets/, e.g. audio/learn/letters/a.ogg).
  /// Spoken sounds play even with sound effects off: the player asked for them.
  Future<void> playVoice(String path) async {
    try {
      _voice ??= AudioPlayer()..setAudioContext(_sfxContext);
      await _voice!.stop();
      await _voice!.play(AssetSource(path), volume: 1);
    } catch (_) {}
  }

  /// Ascending pentatonic note for the n-th selected wheel letter (1-based).
  void letterNote(int n) => play(Sfx.values[Sfx.letter1.index + (n - 1).clamp(0, 7)], volume: 0.35);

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

  /// Background tracks (`assets/audio/bgm/<id>.mp3`), all original and synthesized by
  /// tools/audio/synth.py. Order is the order shown in the settings picker.
  static const tracks = ['ambient_1', 'ambient_2', 'mountain', 'meadow', 'govend', 'festival', 'poet'];

  /// The track that suits a place's category; landmarks alternate between the two oldest pieces.
  static String trackForCategory(String category, int phaseOrder) {
    switch (category) {
      case 'nature':
        return 'mountain';
      case 'wildlife':
        return 'meadow';
      case 'music':
        return 'govend';
      case 'culture':
      case 'food':
        return 'festival';
      case 'poet':
      case 'book':
        return 'poet';
      default:
        return phaseOrder.isOdd ? 'ambient_1' : 'ambient_2';
    }
  }

  /// 'auto' or a fixed track id (user setting).
  String musicChoice = 'auto';
  String _autoTrack = 'ambient_1';
  String? _playing;

  String get _wanted => tracks.contains(musicChoice) ? musicChoice : _autoTrack;

  /// Screens that speak (Learn Kurdish) hold the music: it stops while they are open and
  /// comes back when the last one closes.
  int _holds = 0;

  void holdMusic() {
    _holds++;
    unawaited(_pauseBgm());
  }

  void releaseMusic() {
    if (_holds > 0) _holds--;
    if (_holds == 0 && _inForeground) unawaited(resumeAll());
  }

  Future<void> _pauseBgm() async {
    try {
      if (_bgm?.state == PlayerState.playing) await _bgm!.pause();
    } catch (_) {}
  }

  Future<void> startMusic() async {
    if (!musicEnabled || _bgmStarted || _holds > 0) return;
    _bgmStarted = true;
    try {
      _bgm ??= AudioPlayer();
      await _bgm!.setReleaseMode(ReleaseMode.loop);
      _playing = _wanted;
      await _bgm!.play(AssetSource('audio/bgm/$_playing.mp3'), volume: 0.4);
    } catch (e) {
      _bgmStarted = false;
    }
  }

  Future<void> _restartIfChanged() async {
    if (_bgmStarted && _playing != _wanted) {
      await stopMusic();
      await startMusic();
    }
  }

  /// Called when a place's level opens: in 'auto' mode the music follows the place.
  Future<void> playForPhase(String category, int phaseOrder) async {
    _autoTrack = trackForCategory(category, phaseOrder);
    await _restartIfChanged();
  }

  /// User picked 'auto' or a track in settings: switch right away so they can hear it.
  Future<void> setMusicChoice(String choice) async {
    musicChoice = choice;
    if (!musicEnabled) return;
    if (!_bgmStarted) {
      await startMusic();
    } else {
      await _restartIfChanged();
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

  /// Lifecycle calls run one after another: Android reports hidden/paused/resumed in quick
  /// succession and the platform calls must not overtake each other.
  Future<void> _lifecycle = Future.value();
  bool _inForeground = true;

  Future<void> pauseAll() {
    _inForeground = false;
    return _lifecycle = _lifecycle.then((_) async {
      if (_inForeground) return; // already back in front
      try {
        if (_bgm?.state == PlayerState.playing) await _bgm!.pause();
      } catch (e) {
        debugPrint('Audio pause failed: $e');
      }
    });
  }

  /// Back in the foreground: make sure the music plays again. Android can also pause it on its
  /// own (another app such as a video takes audio focus), so don't rely on our own pause flag.
  Future<void> resumeAll() {
    _inForeground = true;
    return _lifecycle = _lifecycle.then((_) async {
      if (!musicEnabled || !_inForeground || _holds > 0) return;
      try {
        if (_bgm == null || !_bgmStarted) {
          await startMusic();
        } else if (_bgm!.state != PlayerState.playing) {
          await _bgm!.resume();
        }
      } catch (e) {
        debugPrint('Audio resume failed: $e');
      }
      debugPrint('Audio resumed: started=$_bgmStarted state=${_bgm?.state}');
    });
  }
}

enum HapticKind { selection, light, medium, heavy }
