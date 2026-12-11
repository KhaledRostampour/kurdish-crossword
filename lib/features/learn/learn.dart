import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';

/// One "Learn Kurdish" lesson: teaching cards, then letter-wheel practice.
/// Built by tools/learn/build_learn.py into assets/data/DIALECT/learn.json.
class Lesson {
  Lesson({
    required this.id,
    required this.icon,
    required this.title,
    required this.titleEn,
    required this.review,
    required this.cards,
    required this.practice,
    this.unit = '',
    this.unitTitle = '',
    this.unitEn = '',
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
    id: j['id'] as String,
    icon: j['icon'] as String,
    title: j['title'] as String,
    titleEn: j['titleEn'] as String,
    review: j['review'] as bool? ?? false,
    unit: j['unit'] as String? ?? '',
    unitTitle: j['unitTitle'] as String? ?? '',
    unitEn: j['unitEn'] as String? ?? '',
    cards: [for (final c in j['cards'] as List) LessonCard(c as Map<String, dynamic>)],
    practice: [for (final p in j['practice'] as List) PracticeWord.fromJson(p as Map<String, dynamic>)],
  );

  final String id;
  final String icon;
  final String title;
  final String titleEn;

  /// Review lessons hide the word and give only its meaning.
  final bool review;

  /// Unit the lesson belongs to (letters, nouns, verbs…), with its title for headers.
  final String unit;
  final String unitTitle;
  final String unitEn;
  final List<LessonCard> cards;
  final List<PracticeWord> practice;

  IconData get iconData => switch (icon) {
    'record_voice_over' => Icons.record_voice_over_rounded,
    'abc' => Icons.abc_rounded,
    'translate' => Icons.translate_rounded,
    'hearing' => Icons.hearing_rounded,
    'link' => Icons.link_rounded,
    'sync_alt' => Icons.sync_alt_rounded,
    'forum' => Icons.forum_rounded,
    'emoji_events' => Icons.emoji_events_rounded,
    'label' => Icons.label_rounded,
    'filter_none' => Icons.filter_none_rounded,
    'pin' => Icons.pin_rounded,
    'palette' => Icons.palette_rounded,
    'family_restroom' => Icons.family_restroom_rounded,
    'calendar_month' => Icons.calendar_month_rounded,
    'people' => Icons.people_rounded,
    'badge' => Icons.badge_rounded,
    'back_hand' => Icons.back_hand_rounded,
    'auto_awesome' => Icons.auto_awesome_rounded,
    'leaderboard' => Icons.leaderboard_rounded,
    'directions_run' => Icons.directions_run_rounded,
    'do_not_disturb_on' => Icons.do_not_disturb_on_rounded,
    'history' => Icons.history_rounded,
    'restaurant' => Icons.restaurant_rounded,
    'favorite' => Icons.favorite_rounded,
    'campaign' => Icons.campaign_rounded,
    'help' => Icons.help_rounded,
    'place' => Icons.place_rounded,
    'emoji_objects' => Icons.emoji_objects_rounded,
    'update' => Icons.update_rounded,
    'checkroom' => Icons.checkroom_rounded,
    'menu_book' => Icons.menu_book_rounded,
    'directions_bus' => Icons.directions_bus_rounded,
    'schedule' => Icons.schedule_rounded,
    'medical_services' => Icons.medical_services_rounded,
    'shopping_bag' => Icons.shopping_bag_rounded,
    'explore' => Icons.explore_rounded,
    'kitchen' => Icons.kitchen_rounded,
    'sports_soccer' => Icons.sports_soccer_rounded,
    'celebration' => Icons.celebration_rounded,
    _ => Icons.school_rounded,
  };
}

/// A teaching card. [kind] is letter, note, table, pair, build or sentence;
/// the fields used by each kind are listed in tools/learn/learn_content.py.
class LessonCard {
  LessonCard(this.raw);
  final Map<String, dynamic> raw;

  String get kind => raw['k'] as String;
  String str(String key) => raw[key] as String? ?? '';
  List<String> list(String key) => ((raw[key] as List?) ?? const []).cast<String>();
  List<List<String>> get rows => [for (final r in (raw['rows'] as List? ?? const [])) (r as List).cast<String>()];
}

class PracticeWord {
  PracticeWord({required this.word, required this.en, this.context});
  factory PracticeWord.fromJson(Map<String, dynamic> j) => PracticeWord(word: j['w'] as String, en: j['en'] as String, context: j['ctx'] as String?);

  /// Tile form (uppercase Kurmanji, ھ for Sorani /h/).
  final String word;
  final String en;

  /// The sentence the word comes from. With ___ it is a fill-in-the-blank: the word stays hidden.
  final String? context;

  bool get isBlank => context?.contains('___') ?? false;

  List<String> get glyphs => KurdishText.glyphs(word);
}

final lessonsProvider = FutureProvider.family<List<Lesson>, Dialect>((ref, d) async {
  final raw = jsonDecode(await rootBundle.loadString('assets/data/${d.assetFolder}/learn.json')) as List;
  return [for (final l in raw) Lesson.fromJson(l as Map<String, dynamic>)];
});

/// Sorani letters that never join the letter after them.
const soraniNonJoining = {'ا', 'د', 'ر', 'ڕ', 'ز', 'ژ', 'و', 'ۆ', 'ە'};

/// The written shapes of a Sorani letter: alone, start, middle, end (two for non-joining letters).
List<String> soraniForms(String g) {
  const t = 'ـ';
  if (g.runes.length != 1) return [g];
  if (soraniNonJoining.contains(g)) return [g, '$t$g'];
  return [g, '$g$t', '$t$g$t', '$t$g'];
}

/// A lesson is open once the one before it is finished.
bool lessonUnlocked(List<Lesson> all, int i, Set<String> done) => i == 0 || done.contains(all[i - 1].id) || done.contains(all[i].id);

/// Pronunciation clips bundled under assets/audio/learn/ (Lingua Libre recordings, CC BY-SA).
final voiceClipsProvider = FutureProvider<Set<String>>((ref) async {
  try {
    final m = await AssetManifest.loadFromAssetBundle(rootBundle);
    return {
      for (final a in m.listAssets())
        if (a.startsWith('assets/audio/learn/')) a.substring('assets/'.length),
    };
  } catch (_) {
    return {};
  }
});

/// The recorded Kurmanji letter that matches a Sorani letter's sound.
const _soraniSound = {
  'ا': 'a', 'ە': 'e', 'ێ': 'ê', 'ۆ': 'o', 'و': 'u', 'ی': 'î', 'ب': 'b', 'پ': 'p', 'ت': 't', 'ن': 'n', 'م': 'm', //
  'د': 'd', 'ر': 'r', 'ڕ': 'r_heavy', 'ز': 'z', 'ژ': 'j', 'س': 's', 'ش': 'ş', 'ک': 'k', 'گ': 'g', 'ق': 'q', //
  'ف': 'f', 'ڤ': 'v', 'ل': 'l', 'ڵ': 'l_heavy', 'ھ': 'h', 'ج': 'c', 'چ': 'ç', 'خ': 'x', 'غ': 'x_heavy', 'ح': 'h_heavy',
};

/// Clip for a letter card, or null when none is bundled.
String? letterClip(String g, Dialect d, Set<String> clips) {
  final key = d == Dialect.sorani ? _soraniSound[g] : KurdishText.display(g, d);
  final path = 'audio/learn/letters/$key.ogg';
  return key != null && clips.contains(path) ? path : null;
}

/// Clip for a word (Kurmanji recordings only), or null.
String? wordClip(String word, Dialect d, Set<String> clips) {
  final path = d == Dialect.kurmanji ? 'audio/learn/kmr/${KurdishText.display(word, d)}.ogg' : 'audio/learn/ckb/${soraniClipName(word)}.ogg';
  return clips.contains(path) ? path : null;
}

/// Sorani clip file name: prose letters (ه not ھ, ی, ک), no ZWNJ or tatweel, _ for spaces.
String soraniClipName(String word) =>
    word.trim().replaceAll('ھ', 'ه').replaceAll('ي', 'ی').replaceAll('ك', 'ک').replaceAll(RegExp('[\u200C\u0640]'), '').replaceAll(RegExp(r'\s+'), '_');
