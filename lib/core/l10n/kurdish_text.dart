import 'dialect.dart';

/// Deterministic Kurdish text helpers. Never relies on the device locale
/// (Turkish locales would turn `i` into `İ`).
///
/// Must stay in parity with tools/crossword_generator/kurdish.py.
class KurdishText {
  KurdishText._();

  static const String _kmrLower = 'abcçdeêfghiîjklmnopqrsştuûvwxyz';
  static const String _kmrUpper = 'ABCÇDEÊFGHIÎJKLMNOPQRSŞTUÛVWXYZ';

  static final Map<String, String> _toUpper = {
    for (var i = 0; i < _kmrLower.length; i++) _kmrLower[i]: _kmrUpper[i],
    for (var i = 0; i < _kmrUpper.length; i++) _kmrUpper[i]: _kmrUpper[i],
  };
  static final Map<String, String> _toLower = {
    for (var i = 0; i < _kmrUpper.length; i++) _kmrUpper[i]: _kmrLower[i],
  };

  static const Set<String> soraniAlphabet = {
    'ئ', 'ا', 'ب', 'پ', 'ت', 'ج', 'چ', 'ح', 'خ', 'د', 'ر', 'ڕ', 'ز', 'ژ', //
    'س', 'ش', 'ع', 'غ', 'ف', 'ڤ', 'ق', 'ک', 'گ', 'ل', 'ڵ', 'م', 'ن', 'ھ', //
    'ە', 'و', 'ۆ', 'ی', 'ێ',
  };

  static final RegExp _arabicMarks = RegExp('[ـً-ٰٟ‌‍‎‏]');

  /// Canonical tile form used for matching (uppercase Kurmanji, ھ for Sorani /h/).
  static String normalize(String input, Dialect dialect) {
    final s = input.trim();
    if (s.isEmpty) return '';
    if (dialect == Dialect.kurmanji) {
      final composed = s
          .replaceAll('ç', 'ç')
          .replaceAll('Ç', 'Ç')
          .replaceAll('ê', 'ê')
          .replaceAll('Ê', 'Ê')
          .replaceAll('î', 'î')
          .replaceAll('Î', 'Î')
          .replaceAll('ş', 'ş')
          .replaceAll('Ş', 'Ş')
          .replaceAll('û', 'û')
          .replaceAll('Û', 'Û');
      final b = StringBuffer();
      for (final r in composed.runes) {
        final m = _toUpper[String.fromCharCode(r)];
        if (m != null) b.write(m);
      }
      return b.toString();
    }
    final t = s
        .replaceAll(_arabicMarks, '')
        .replaceAll('ك', 'ک')
        .replaceAll('ي', 'ی')
        .replaceAll('ى', 'ی')
        .replaceAll('ة', 'ە')
        .replaceAll('ه', 'ھ');
    final b = StringBuffer();
    for (final r in t.runes) {
      final ch = String.fromCharCode(r);
      if (soraniAlphabet.contains(ch)) b.write(ch);
    }
    return b.toString();
  }

  /// Splits a normalized word into tile glyphs (1 glyph = 1 tile).
  static List<String> glyphs(String word) =>
      word.runes.map(String.fromCharCode).toList(growable: false);

  /// Natural reading form for lists / share text: lowercase Kurmanji, connected Sorani.
  static String display(String word, Dialect dialect) {
    if (dialect == Dialect.kurmanji) {
      final b = StringBuffer();
      for (final g in glyphs(word)) {
        b.write(_toLower[g] ?? g);
      }
      return b.toString();
    }
    return word;
  }

  /// Title-case for Kurmanji (first letter upper), unchanged for Sorani.
  static String titleCase(String word, Dialect dialect) {
    if (dialect == Dialect.sorani || word.isEmpty) return word;
    final d = display(word, dialect);
    final g = glyphs(d);
    return (_toUpper[g.first] ?? g.first) + g.skip(1).join();
  }

  static const _easternDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  /// Formats a number with Eastern Arabic digits for Sorani.
  static String number(num value, Dialect dialect) {
    final s = value.toString();
    if (dialect == Dialect.kurmanji) return s;
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final d = int.tryParse(ch);
      b.write(d == null ? ch : _easternDigits[d]);
    }
    return b.toString();
  }
}
