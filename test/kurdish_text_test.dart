import 'package:flutter_test/flutter_test.dart';
import 'package:peyvistan/core/l10n/dialect.dart';
import 'package:peyvistan/core/l10n/kurdish_text.dart';

void main() {
  group('Kurmanji', () {
    test('uppercases with the Kurdish table, not locale rules', () {
      expect(KurdishText.normalize('şêr', Dialect.kurmanji), 'ŞÊR');
      expect(KurdishText.normalize('çîrok', Dialect.kurmanji), 'ÇÎROK');
      // Turkish dotted/dotless I must not leak in.
      expect(KurdishText.normalize('isîn', Dialect.kurmanji), 'ISÎN');
    });
    test('composes decomposed letters', () {
      expect(KurdishText.normalize('şêr', Dialect.kurmanji), 'ŞÊR');
    });
    test('display / titleCase', () {
      expect(KurdishText.display('ŞÊR', Dialect.kurmanji), 'şêr');
      expect(KurdishText.titleCase('ŞÊR', Dialect.kurmanji), 'Şêr');
    });
  });

  group('Sorani', () {
    test('maps Arabic look-alikes to Kurdish letters', () {
      expect(KurdishText.normalize('كتيب', Dialect.sorani), 'کتیب');
    });
    test('h is always heh doachashmee, vowel e stays ە', () {
      expect(KurdishText.normalize('هەوا', Dialect.sorani), 'ھەوا');
    });
    test('strips tatweel and harakat', () {
      expect(KurdishText.normalize('نـــانَ', Dialect.sorani), 'نان');
    });
    test('glyph count equals tile count', () {
      expect(KurdishText.glyphs('ڕۆژ').length, 3);
    });
    test('Eastern Arabic digits', () {
      expect(KurdishText.number(120, Dialect.sorani), '١٢٠');
      expect(KurdishText.number(120, Dialect.kurmanji), '120');
    });
  });
}
