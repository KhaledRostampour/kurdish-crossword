import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/dialect.dart';
import '../../core/l10n/kurdish_text.dart';

/// What we know about one word: a Kurdish definition, an English gloss and
/// links to Wiktionary / Wikipedia (all from openly licensed sources).
class WordInfo {
  const WordInfo({this.ku, this.en, this.alt, this.wikt, this.wiki, this.vejin, this.draft = false});

  factory WordInfo.fromJson(Map<String, dynamic> j) => WordInfo(
    ku: j['ku'] as String?,
    en: j['en'] as String?,
    alt: j['alt'] as String?,
    wikt: j['wikt'] as String?,
    wiki: j['wiki'] as String?,
    vejin: j['vejin'] as String?,
    draft: j['draft'] as bool? ?? false,
  );

  /// This entry with the player's own meanings ([m] keys ku, alt, en) laid over it.
  WordInfo withMine(Map<String, String>? m) => m == null
      ? this
      : WordInfo(
          ku: (m['ku'] ?? '').isEmpty ? ku : m['ku'],
          en: (m['en'] ?? '').isEmpty ? en : m['en'],
          alt: (m['alt'] ?? '').isEmpty ? alt : m['alt'],
          wikt: wikt,
          wiki: wiki,
          vejin: vejin,
        );

  WordInfo withVejin(String url) => WordInfo(ku: ku, en: en, alt: alt, wikt: wikt, wiki: wiki, vejin: vejin ?? url, draft: draft);

  final String? ku;
  final String? en;

  /// The same word in the other dialect (Kurmanji for a Sorani word, Sorani for a Kurmanji one).
  final String? alt;
  final String? wikt;
  final String? wiki;

  /// Link to the word on an online Kurdish dictionary.
  final String? vejin;

  /// The meaning is a draft written for the game, still waiting for review.
  final bool draft;

  bool get hasMeaning => (ku?.isNotEmpty ?? false) || (en?.isNotEmpty ?? false) || (alt?.isNotEmpty ?? false);
}

/// Where "Send suggestion" mails a player's corrected meaning. Empty: the share menu opens instead.
const suggestionsEmail = '';

class Glossary {
  Glossary(this.dialect, this._entries);
  final Dialect dialect;
  final Map<String, WordInfo> _entries;

  /// Every word gets an online-dictionary search link (built from the word, so the
  /// bundled file stays small); an explicit "vejin" value in the data wins.
  WordInfo lookup(String word) => (_entries[word] ?? const WordInfo()).withVejin(vejinUri(word).toString());

  Uri vejinUri(String word) =>
      Uri.https('lex.vejin.net', dialect == Dialect.sorani ? '/ck/search' : '/nk/search', {'t': KurdishText.display(word, dialect), 'f': '0'});

  int get length => _entries.length;

  /// A search page that works for any word, used when there is no direct link.
  Uri searchUri(String word) => Uri.https('ku.wiktionary.org', '/w/index.php', {'search': KurdishText.display(word, dialect)});
}

/// Bundled per dialect as `assets/data/DIALECT/glossary.json`; an empty glossary
/// when the file is missing, so the meaning card still offers a lookup link.
final glossaryProvider = FutureProvider.family<Glossary, Dialect>((ref, d) async {
  try {
    final raw = jsonDecode(await rootBundle.loadString('assets/data/${d.assetFolder}/glossary.json')) as Map<String, dynamic>;
    return Glossary(d, {for (final e in raw.entries) e.key: WordInfo.fromJson(e.value as Map<String, dynamic>)});
  } catch (_) {
    return Glossary(d, {});
  }
});
