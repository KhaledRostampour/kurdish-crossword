
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/audio/audio_service.dart';
import '../core/l10n/dialect.dart';
import '../core/l10n/strings.dart';
import '../core/notify/reminder_service.dart';
import '../data/content_repository.dart';
import '../data/user_data.dart';

const _storageKey = 'peyvistan_user_v1';

/// Overridden in main() with the loaded instance.
final prefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());

/// Overridden in main() with the initialised instance.
final audioProvider = Provider<AudioService>((ref) => AudioService());

/// Daily reminder notifications.
final reminderProvider = Provider<ReminderService>((ref) => ReminderService());

final userProvider = NotifierProvider<UserNotifier, UserData>(UserNotifier.new);

class UserNotifier extends Notifier<UserData> {
  @override
  UserData build() {
    final prefs = ref.read(prefsProvider);
    final raw = prefs.getString(_storageKey);
    UserData u;
    if (raw == null) {
      u = UserData();
    } else {
      try {
        u = UserData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        u = UserData();
      }
    }
    final audio = ref.read(audioProvider);
    audio
      ..sfxEnabled = u.sfx
      ..musicEnabled = u.music
      ..musicChoice = u.musicTrack
      ..hapticsEnabled = u.haptics;
    return u;
  }

  /// Applies a mutation on a copy, publishes it and persists immediately.
  void update(void Function(UserData u) change) {
    final next = state.copy();
    change(next);
    state = next;
    ref.read(prefsProvider).setString(_storageKey, jsonEncode(next.toJson()));
  }

  bool spendStars(int amount) {
    if (state.stars < amount) return false;
    update((u) => u.stars -= amount);
    return true;
  }

  bool spendGems(int amount) {
    if (state.gems < amount) return false;
    update((u) => u.gems -= amount);
    return true;
  }

  void addStars(int amount) => update((u) => u.stars += amount);
  void addGems(int amount) => update((u) => u.gems += amount);

  void setDialect(Dialect d) => update((u) => u.dialect = d);

  void resetDialect(Dialect d) => update((u) => u.progress.remove(d));
}

final dialectProvider = Provider<Dialect>((ref) => ref.watch(userProvider.select((u) => u.dialect)) ?? Dialect.sorani);

final stringsProvider = Provider<S>((ref) => S(ref.watch(dialectProvider)));

final contentProvider = FutureProvider.family<Content, Dialect>((ref, d) => Content.load(d));

/// Current dialect content (null while loading).
final currentContentProvider = Provider<Content?>((ref) {
  final d = ref.watch(dialectProvider);
  return ref.watch(contentProvider(d)).value;
});
