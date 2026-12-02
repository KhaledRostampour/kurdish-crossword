import 'package:flutter/widgets.dart';

/// The two Kurdish dialects supported by Peyvistan.
enum Dialect {
  sorani,
  kurmanji;

  bool get isRtl => this == Dialect.sorani;

  TextDirection get textDirection => isRtl ? TextDirection.rtl : TextDirection.ltr;

  String get fontFamily => isRtl ? 'Vazirmatn' : 'Nunito';

  String get assetFolder => name;

  String get code => isRtl ? 'ckb' : 'kmr';

  String get nativeName => isRtl ? 'سۆرانی' : 'Kurmancî';

  String get nativeSubtitle =>
      isRtl ? 'کوردیی ناوەندی • ئەلفوبێی عەرەبی' : 'Kurdiya Bakur • Alfabeya Latînî';

  String get directionHint => isRtl ? 'لە ڕاستەوە بۆ چەپ' : 'Ji çepê ber bi rastê';

  static Dialect fromName(String? value) =>
      value == 'kurmanji' ? Dialect.kurmanji : Dialect.sorani;
}
