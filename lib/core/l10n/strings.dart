import 'dialect.dart';
import 'kurdish_text.dart';

/// All UI copy in Sorani (ckb) and Kurmanji (kmr).
class S {
  const S(this.dialect);
  final Dialect dialect;

  bool get _s => dialect == Dialect.sorani;
  String n(num v) => KurdishText.number(v, dialect);

  // ---------------------------------------------------------------- brand
  String get appName => _s ? 'خەزێنە' : 'Xezêne';
  String get tagline => _s ? 'گەشتێک بەناو وشە و کوردستاندا' : 'Rêwîtiyek di nav peyv û Kurdistanê de';
  static const chooseDialectSorani = 'زاراوەکەت هەڵبژێرە';
  static const chooseDialectKurmanji = 'Zaravayê xwe hilbijêre';
  static const switchLaterSorani = 'دەتوانیت هەر کاتێک لە ڕێکخستنەکان زاراوە بگۆڕیت، پێشکەوتنی هەردووکیان جیا پاشەکەوت دەکرێت.';
  static const switchLaterKurmanji = 'Tu dikarî her dem di mîhengan de zaravayê biguherînî; pêşketina her duyan cuda tê tomarkirin.';
  String get loading => _s ? 'ئامادەکردن…' : 'Tê amadekirin…';

  // ---------------------------------------------------------------- common
  String get close => _s ? 'داخستن' : 'Bigire';
  String get cancel => _s ? 'هەڵوەشاندنەوە' : 'Betal bike';
  String get ok => _s ? 'باشە' : 'Baş e';
  String get gotIt => _s ? 'تێگەیشتم' : 'Fêm kir';
  String get yes => _s ? 'بەڵێ' : 'Erê';
  String get no => _s ? 'نەخێر' : 'Na';
  String get collect => _s ? 'وەرگرتن' : 'Wergire';
  String get claim => _s ? 'وەرگرتن' : 'Wergire';
  String get tapToClaim => _s ? 'دەست لێدە بۆ وەرگرتن' : 'Ji bo wergirtinê bitikîne';
  String get letsGo => _s ? 'با بڕۆین!' : 'Em biçin!';
  String get continueText => _s ? 'بەردەوامبە' : 'Berdewam bike';
  String get stars => _s ? 'ئەستێرە' : 'Stêrk';
  String get gems => _s ? 'گەوهەر' : 'Gewher';
  String get free => _s ? 'بێبەرامبەر' : 'Belaş';
  String get comingSoon => _s ? 'بەم زووانە' : 'Di nêz de';
  String get testModeNote => _s ? 'دۆخی تاقیکردنەوە: هیچ پارەیەک وەرناگیرێت.' : 'Moda ceribandinê: tu pere nayê girtin.';

  // ---------------------------------------------------------------- home / journey
  String get level => _s ? 'ئاست' : 'Ast';
  String levelN(int v) => _s ? 'ئاستی ${n(v)}' : 'ASTA ${n(v)}';
  String levelShort(int v) => _s ? 'ئاستی ${n(v)}' : 'Asta ${n(v)}';
  String levelsRange(int a, int b) => _s ? 'ئاستەکانی ${n(a)} – ${n(b)}' : 'Ast ${n(a)} – ${n(b)}';
  String get journey => _s ? 'گەشت' : 'Rêwîtî';
  String get journeyTitle => _s ? 'گەشتی کوردستان' : 'Rêwîtiya Kurdistanê';
  String get journeySubtitle => _s ? 'شوێنەوار، سروشت، شاعیر و کەلەپووری کوردی' : 'Şûnwar, xweza, helbestvan û kelepora kurdî';
  String get locked => _s ? 'داخراوە' : 'Girtî';
  String get completed => _s ? 'تەواو بوو' : 'Temam bû';
  String get current => _s ? 'ئێستا' : 'Niha';
  String get postcards => _s ? 'کارتپۆستاڵەکان' : 'Kartpostal';
  String get postcardAlbum => _s ? 'ئەلبوومی کارتپۆستاڵ' : 'Albûma kartpostalan';
  String postcardCount(int a, int b) => _s ? '${n(a)} لە ${n(b)}' : '${n(a)} ji ${n(b)}';
  String get chestProgress => _s ? 'سندووقی دیاری' : 'Sindoqa diyariyê';
  String get dailyPuzzle => _s ? 'پەندی ڕۆژ' : 'Gotina rojê';
  String get noAds => _s ? 'بێ ڕیکلام' : 'Bê reklam';
  String get info => _s ? 'زانیاری' : 'Agahî';
  String get profile => _s ? 'پرۆفایل' : 'Profîl';
  String get store => _s ? 'فرۆشگا' : 'Firoşgeh';
  String get settings => _s ? 'ڕێکخستنەکان' : 'Mîheng';
  String get home => _s ? 'سەرەکی' : 'Sereke';

  // ---------------------------------------------------------------- tutorial
  String tutSwipe(String word) => _s ? 'پیتەکانی وشەی «$word» ڕابکێشە.' : 'Tîpên peyva «$word» bi tiliya xwe bikişîne.';
  String get tutSwipeAny => _s ? 'پیتەکان بە یەکەوە ببەستە بۆ دروستکردنی وشە.' : 'Tîpan bi hev ve girê bide û peyvan çêke.';
  String get tutExtra => _s ? 'وشەیەکی زیادەت دۆزییەوە! وشە زیادەکان لێرە کۆ دەبنەوە.' : 'Te peyveke zêde dît! Peyvên zêde li vir tên berhevkirin.';
  String get tutShuffle => _s ? 'دوگمەی تێکەڵکردن یارمەتیت دەدات وشە زووتر بدۆزیتەوە.' : 'Bişkoka tevlihevkirinê alîkariya te dike ku peyvan zûtir bibînî.';
  String get tutHint => _s ? 'ئەگەر گیرت خوارد، گڵۆپ پیتێک ئاشکرا دەکات.' : 'Heke tu asê bimînî, ronahî tîpekê eşkere dike.';
  String get tutHammer => _s ? 'چەکوش هەر پیتێک کە بتەوێت ئاشکرای دەکات.' : 'Çakûç her tîpa ku tu bixwazî eşkere dike.';
  String get tutTapTile => _s ? 'بۆ ئاشکراکردنی پیت، دەست لە خانەیەک بدە.' : 'Ji bo eşkerekirina tîpê, li çargoşeyekê bixe.';
  String get tutBird => _s ? 'بولبولە زێڕینەکە بگرە! وشەی ئەو خانەیە بدۆزەرەوە.' : 'Bilbila zêrîn bigire! Peyva wê çargoşeyê bibîne.';

  // ---------------------------------------------------------------- gameplay
  String get shuffle => _s ? 'تێکەڵکردن' : 'Tevlihev';
  String get hint => _s ? 'گڵۆپ' : 'Ronahî';
  String get hammer => _s ? 'چەکوش' : 'Çakûç';
  String get rocket => _s ? 'مووشەک' : 'Roket';
  String get targetBanner => _s ? 'لە هەر خانەیەکی بەتاڵ بدە بۆ ئاشکراکردنی پیتەکەی' : 'Li her çargoşeyeke vala bixe da ku tîpa wê derkeve';
  String get notEnoughStars => _s ? 'ئەستێرەی پێویستت نییە!' : 'Stêrkên te têrê nakin!';
  String get notEnoughGems => _s ? 'گەوهەری پێویستت نییە!' : 'Gewherên te têrê nakin!';
  String get alreadyFound => _s ? 'پێشتر دۆزراوەتەوە' : 'Berê hat dîtin';
  String get rocketLocked => _s ? 'لە ئاستی ١٠ دەکرێتەوە' : 'Li asta 10an vedibe';
  String get watchAdStars => _s ? 'ڤیدیۆ ببینە  +٢٥' : 'Vîdyoyê temaşe bike  +25';

  // ---------------------------------------------------------------- bonus words
  String get bonusTitle => _s ? 'وشە زیادەکان' : 'Peyvên zêde';
  String get bonusSubtitle => _s ? 'وشەی دروست کە لەم ئاستەدا نین' : 'Peyvên rast ên ku di vê astê de nînin';
  String get bonusDesc => _s
      ? 'هەر وشەیەکی دروستی کوردی کە لە خشتەکەدا نییە بدۆزەرەوە. هەر ١٠ وشە = +٢٠ ئەستێرە!'
      : 'Her peyveke kurdî ya rast a ku di tabloyê de tune bibîne. Her 10 peyv = +20 stêrk!';
  String get noBonusYet => _s ? 'هێشتا هیچ وشەیەکی زیادەت نەدۆزیوەتەوە' : 'Hêj te tu peyveke zêde nedîtiye';
  String bonusAvailable(int found, int total) => _s ? '${n(found)} لە ${n(total)} وشەی شاراوە' : '${n(found)} ji ${n(total)} peyvên veşartî';

  // ---------------------------------------------------------------- level complete
  List<String> get praise => _s
      ? const ['نایابە!', 'ئافەرین!', 'بژیت!', 'زۆر باشە!', 'دەستخۆش!', 'سەرکەوتوو بیت!']
      : const ['Bêhempa!', 'Aferîn!', 'Bijî!', 'Gelek baş e!', 'Destxweş!', 'Serkeftî be!'];
  String get levelComplete => _s ? 'ئاستەکە تەواو بوو!' : 'Ast temam bû!';
  String get nextLevel => _s ? 'ئاستی داهاتوو' : 'Asta din';
  String get doubleReward => _s ? 'دوو هێندە (ڤیدیۆ)' : '2× (Vîdyo)';
  String get reward => _s ? 'خەڵات' : 'Xelat';

  // ---------------------------------------------------------------- phases
  String get startJourney => _s ? 'دەست پێ بکە' : 'Dest pê bike';
  String get phaseComplete => _s ? 'قۆناغەکە تەواو بوو!' : 'Beş temam bû!';
  String get newPostcard => _s ? 'کارتپۆستاڵێکی نوێ!' : 'Kartpostaleke nû!';
  String get readStory => _s ? 'چیرۆکەکە بخوێنەوە' : 'Çîrokê bixwîne';
  String get aboutThis => _s ? 'دەربارەی ئەم شوێنە' : 'Derbarê vê derê de';
  String get share => _s ? 'هاوبەشکردن' : 'Parve bike';
  String shareText(String title) => _s
      ? 'من لە یاری خەزێنە گەیشتمە «$title»! وشە کوردییەکان بدۆزەرەوە و کوردستان بناسە.'
      : 'Ez di lîstika Xezêneyê de gihîştim «$title»! Peyvên kurdî bibîne û Kurdistanê nas bike.';
  String category(String c) {
    switch (c) {
      case 'landmark':
        return _s ? 'شوێنەواری مێژوویی' : 'Şûnwarê dîrokî';
      case 'nature':
        return _s ? 'سروشتی کوردستان' : 'Xwezaya Kurdistanê';
      case 'poet':
        return _s ? 'شاعیر و ئەدیب' : 'Helbestvan û edîb';
      case 'book':
        return _s ? 'شاکاری ئەدەبی' : 'Berhema klasîk';
      case 'culture':
        return _s ? 'کەلەپوور و نەریت' : 'Çand û kevneşopî';
      case 'music':
        return _s ? 'مۆسیقا و دەنگ' : 'Muzîk û deng';
      case 'food':
        return _s ? 'خوان و نەریت' : 'Sifre û kevneşopî';
      case 'wildlife':
        return _s ? 'ئاژەڵ و ڕووەک' : 'Ajal û riwek';
      default:
        return 'Kurdistan';
    }
  }

  // ---------------------------------------------------------------- rewards / gifts
  String get welcomeGift => _s ? 'دیاریی بەخێرهاتن' : 'Diyariya bi xêr hatinê';
  String get welcomeGiftDesc => _s
      ? 'ئەستێرە و گەوهەر یارمەتیت دەدەن گڵۆپ، چەکوش و زۆر شتی تر بەکاربهێنیت. خۆشی ببینە!'
      : 'Stêrk û gewher alîkariya te dikin ku ronahî, çakûç û gelek tiştên din bi kar bînî. Kêfa xwe bike!';
  String get chestTitle => _s ? 'سندووقی دیاری' : 'Sindoqa diyariyê';
  String get mysteryBox => _s ? 'سندووقی نهێنی' : 'Sindoqa veşartî';
  String get birdCaught => _s ? 'بولبولە زێڕینەکەت گرت و بوو بە سندووقێکی نهێنی!' : 'Te bilbila zêrîn girt û bû sindoqeke veşartî!';
  String get openNow => _s ? 'ئێستا بیکەرەوە' : 'Niha veke';
  String opensIn(String t) => _s ? 'دەکرێتەوە لە: $t' : 'Vedibe di: $t';
  String get open => _s ? 'کردنەوە' : 'Veke';

  // ---------------------------------------------------------------- store
  String get storeTitle => _s ? 'فرۆشگا' : 'Firoşgeh';
  String get specialOffer => _s ? 'پێشکەشی تایبەتی' : 'Pêşkêşiya taybet';
  String get boosterBundle => _s ? 'پاکێجی یارمەتی' : 'Pakêta alîkariyê';
  String get explorerBundle => _s ? 'پاکێجی گەشتیار' : 'Pakêta gerokê';
  String get scholarBundle => _s ? 'پاکێجی زانا' : 'Pakêta zanyar';
  String get buyMoreSaveMore => _s ? 'زیاتر بکڕە، کەمتر بدە' : 'Zêdetir bikire, kêmtir bide';
  String get starPacks => _s ? 'ئەستێرەکان' : 'Stêrk';
  String get gemPacks => _s ? 'گەوهەرەکان' : 'Gewher';
  String get extras => _s ? 'زیادەکان' : 'Zêde';
  String get mostPopular => _s ? 'باوترین' : 'Herî populer';
  String get bestValue => _s ? 'باشترین نرخ' : 'Nirxa herî baş';
  String get removeAdsTitle => _s ? 'لابردنی ڕیکلام' : 'Reklaman rake';
  String get removeAdsDesc => _s
      ? 'بۆ هەمیشە ڕیکلامەکانی نێوان ئاستەکان و پەنجەرەی ڕیکلام لاببە. ڤیدیۆی خەڵاتدار هەر بە ئارەزووی خۆتە.'
      : 'Reklamên di navbera astan de û paceyên reklamê her û her rake. Vîdyoyên xelatdar bi dilê te ne.';
  String get continueWithAds => _s ? 'بەردەوامبوون لەگەڵ ڕیکلام' : 'Bi reklaman berdewam bike';
  String get starterPack => _s ? 'پاکێجی دەستپێک' : 'Pakêta destpêkê';
  String get starterPackDesc => _s ? 'لابردنی ڕیکلام + ٣٠٠ ئەستێرە' : 'Reklaman rake + 300 stêrk';
  String get freeStars => _s ? 'ئەستێرەی بێبەرامبەر' : 'Stêrkên belaş';
  String get watchVideo => _s ? 'ڤیدیۆیەکی کورت ببینە' : 'Vîdyoyeke kurt temaşe bike';
  String get restorePurchases => _s ? 'گەڕاندنەوەی کڕینەکان' : 'Kirînan vegerîne';
  String get purchaseSuccess => _s ? 'کڕینەکە سەرکەوتوو بوو!' : 'Kirîn bi serkeftî pêk hat!';
  String get restoreDone => _s ? 'کڕینەکانت گەڕێندرانەوە.' : 'Kirînên te hatin vegerandin.';
  String get adFreeActive => _s ? 'یارییەکەت بێ ڕیکلامە ✓' : 'Lîstika te bê reklam e ✓';
  String get endsIn => _s ? 'کۆتایی دێت لە' : 'Diqede di';
  String get confirmPurchase => _s ? 'دڵنیایت لەم کڕینە؟' : 'Tu ji vê kirînê piştrast î?';
  String get buy => _s ? 'کڕین' : 'Bikire';

  // ---------------------------------------------------------------- settings
  String get soundEffects => _s ? 'دەنگەکان' : 'Deng';
  String get music => _s ? 'مۆسیقا' : 'Muzîk';
  String get haptics => _s ? 'لەرینەوە' : 'Lerizîn';
  String get dailyReminder => _s ? 'بیرخستنەوەی ڕۆژانە' : 'Bîranîna rojane';
  String get dialectLabel => _s ? 'زاراوە' : 'Zarava';
  String switchDialectConfirm(Dialect target) => _s
      ? 'بگۆڕدرێت بۆ ${target.nativeName}؟ پێشکەوتنی سۆرانییەکەت پارێزراو دەمێنێت.'
      : 'Biguhere ser ${target.nativeName}? Pêşketina te ya Kurmancî parastî dimîne.';
  String get advertiseWithUs => _s ? 'ڕیکلام لەگەڵ ئێمە' : 'Bi me re reklam bike';
  String get credits => _s ? 'سەرچاوەکان و دەربارە' : 'Çavkanî û derbarê me';
  String get privacy => _s ? 'سیاسەتی تایبەتمەندی' : 'Polîtîkaya nepeniyê';
  String get aboutUs => _s ? 'دەربارەی ئێمە و تایبەتمەندی' : 'Derbarê me û nepenî';
  String get testReminder => _s ? 'تاقیکردنەوەی بیرخستنەوە' : 'Bîranînê biceribîne';
  String get testReminderSent => _s ? 'نێردرا! سەیری ئاگادارکردنەوەکان بکە.' : 'Hat şandin! Li agahdariyan binêre.';
  String get testReminderBlocked =>
      _s ? 'ئاگادارکردنەوە ڕێگەپێنەدراوە. لە ڕێکخستنی مۆبایلەکەت ڕێگەی پێ بدە.' : 'Agahdarî ne destûrdar e. Di mîhengên telefonê de destûr bide.';
  String get rateUs => _s ? 'هەڵسەنگاندن' : 'Nirxandin';
  String get version => _s ? 'وەشان' : 'Guherto';
  String get resetProgress => _s ? 'سڕینەوەی پێشکەوتن' : 'Pêşketinê jê bibe';
  String get resetConfirm => _s ? 'هەموو پێشکەوتنی ئەم زاراوەیە دەسڕدرێتەوە. دڵنیایت؟' : 'Hemû pêşketina vê zaravayê dê were jêbirin. Tu piştrast î?';
  String get creditsBody => _s
      ? 'فەرهەنگی وشەکان: KurdishHunspell — سینا ئەحمەدی (CC BY-SA 4.0).\nواتای وشەکان و پەندەکان: ویکیفەرهەنگ و ویکیپیدیا (CC BY-SA 4.0).\nگوڵچن: شیعری شاعیرانی کلاسیک لە ویکیسەرچاوە، وتەی بەناوبانگ لە ویکیگۆتن (CC BY-SA 4.0؛ وەرگێڕانی سۆرانی لەلایەن خەزێنەەوە)؛ کورتە شیعری شاعیرانی نوێ بە ناوی شاعیرەکەوە.\nفۆنتەکان: Vazirmatn و Nunito (SIL OFL).\nدەنگی پیت و وشەکان: Pispor، Ebulfîda، Key Mîrza، Dildadil، Mihemed Qers، Keyomerd — Lingua Libre / Wikimedia Commons (CC BY-SA 4.0 / CC BY 4.0)؛ وشە سۆرانییەکان لە SoraniTTS — فەرهاد ڕەحیمی، نەفیسە ئۆستی ئێراقی، هادی ویسی (Mendeley Data، CC BY 4.0).\nپرسیارەکانی پێشبڕکێ: لەسەر بنەمای ویکیپیدیا و ویکیگۆتن.\nوێنە، مۆسیقا و دەنگە یارییەکان: دروستکراوی تایبەتی خەزێنە (مۆسیقا بە ACE-Step، MIT).'
      : 'Ferhenga peyvan: KurdishHunspell — Sina Ahmadi (CC BY-SA 4.0).\nWateyên peyvan û gotinên pêşiyan: Wîkîferheng û Wîkîpediya (CC BY-SA 4.0).\nGulçin: gotinên navdar ji Wîkîgotinê (CC BY-SA 4.0); kurteberhemên helbestvanên nû bi navê helbestvan.\nFont: Vazirmatn û Nunito (SIL OFL).\nDengê tîp û peyvan: Pispor, Ebulfîda, Key Mîrza, Dildadil, Mihemed Qers, Keyomerd — Lingua Libre / Wikimedia Commons (CC BY-SA 4.0 / CC BY 4.0); peyvên soranî ji SoraniTTS — Farhad Rahimi, Nafiseh Osati Eraghi, Hadi Veisi (Mendeley Data, CC BY 4.0).\nPirsên pêşbaziyê: li ser bingeha Wîkîpediya û Wîkîgotinê.\nWêne, muzîk û dengên lîstikê: bi taybetî ji bo Xezêneyê hatine çêkirin (muzîk bi ACE-Step, MIT).';

  // ---------------------------------------------------------------- profile
  String get nickname => _s ? 'نازناو' : 'Nasnav';
  String get defaultNickname => _s ? 'گەشتیار' : 'Gerok';
  String get chooseAvatar => _s ? 'وێنۆچکە هەڵبژێرە' : 'Avatarê hilbijêre';
  String get statLevels => _s ? 'ئاست' : 'Ast';
  String get statWords => _s ? 'وشە' : 'Peyv';
  String get statPostcards => _s ? 'کارتپۆستاڵ' : 'Kartpostal';
  String get statBonus => _s ? 'وشەی زیادە' : 'Peyvên zêde';
  String get statBirds => _s ? 'بولبولی زێڕین' : 'Bilbilên zêrîn';
  String get statStreak => _s ? 'ڕۆژی بەدوایەک' : 'Rojên li pey hev';
  String get achievements => _s ? 'دەستکەوتەکان' : 'Destkeft';
  String get unlocksAt => _s ? 'دەکرێتەوە لە' : 'Vedibe li';
  String get save => _s ? 'پاشەکەوت' : 'Tomar bike';

  // ---------------------------------------------------------------- daily puzzle
  // unlocks once level 5 is finished (Economy.dailyPuzzleUnlock), so say 'finish', not 'reach'
  String get dailyLocked => _s ? 'ئاستی ٥ تەواو بکە بۆ کردنەوەی پەندی ڕۆژ' : 'Ji bo vekirina gotina rojê asta 5an biqedîne';
  String get dailySolved => _s ? 'پەندی ئەمڕۆت دۆزییەوە!' : 'Te gotina îro dît!';
  String get dailyCome => _s ? 'سبەی وەرەوە بۆ پەندێکی نوێ.' : 'Sibê were ji bo gotineke nû.';

  // ---- glossary
  String get kurdishMeaning => _s ? 'واتا بە سۆرانی' : 'Wate bi kurmancî';
  String get editMeaning => _s ? 'دەستکاریی واتا' : 'Wateyê biguherîne';
  String get yourMeaning => _s ? 'واتای خۆت' : 'Wateya te';
  String get sendSuggestion => _s ? 'ناردنی پێشنیار' : 'Pêşniyarê bişîne';
  String get resetMeaning => _s ? 'گەڕاندنەوەی واتای سەرەکی' : 'Wateya eslî vegerîne';
  String get meaningSaved => _s ? 'واتاکەت پاشەکەوت کرا' : 'Wateya te hat tomarkirin';
  String get editMeaningHint => _s
      ? 'واتاکە بە شێوەی خۆت بنووسە. لەسەر مۆبایلەکەت پاشەکەوت دەکرێت و دەتوانیت بۆمانی بنێریت تا بۆ هەمووان چاکی بکەین.'
      : 'Wateyê bi awayê xwe binivîse. Li ser telefona te tê tomarkirin û tu dikarî ji me re bişînî da ku ji bo her kesî rast bikin.';
  String get labelOtherDialect => _s ? 'بە کرمانجی' : 'Bi soranî';
  String suggestionBody(String word, String ku, String alt, String en) =>
      'Xezêne — ${_s ? 'پێشنیاری واتا' : 'pêşniyara wateyê'}\n${_s ? 'وشە' : 'Peyv'}: $word (${_s ? 'سۆرانی' : 'kurmancî'})\n${_s ? 'کوردی' : 'Kurdî'}: $ku\n${_s ? 'کرمانجی' : 'Soranî'}: $alt\nEnglish: $en';
  String get otherDialectWord => _s ? 'بە کرمانجی' : 'Bi soranî';
  String get englishMeaning => _s ? 'واتا بە ئینگلیزی' : 'Wate bi îngilîzî';
  String get noMeaningYet => _s ? 'هێشتا واتای ئەم وشەیە نەنووسراوە. لە فەرهەنگ بیگەڕێ.' : 'Wateya vê peyvê hêj nehatiye nivîsandin. Di ferhengê de lê bigere.';
  String get openWiktionary => _s ? 'فەرهەنگ (ویکیفەرهەنگ)' : 'Ferheng (Wîkîferheng)';
  String get openOnlineDictionary => _s ? 'فەرهەنگی ئۆنلاین' : 'Ferhenga online';
  String get openWikipedia => _s ? 'ویکیپیدیا' : 'Wîkîpediya';
  String get searchDictionary => _s ? 'لە فەرهەنگ بگەڕێ' : 'Di ferhengê de bigere';
  String get addToMyWords => _s ? 'زیادکردن بۆ وشەکانم' : 'Li peyvên min zêde bike';
  String get inMyWords => _s ? 'لە وشەکانمدایە' : 'Di peyvên min de ye';
  String get myWords => _s ? 'وشەکانم' : 'Peyvên min';
  String get myWordsEmpty => _s
      ? 'هێشتا هیچ وشەیەکت هەڵنەگرتووە. لە کاتی یاریکردندا دەست لە وشەیەکی دۆزراوە بدە بۆ بینینی واتاکەی و هەڵگرتنی.'
      : 'Te hêj tu peyv tomar nekirine. Di lîstikê de li peyveke dîtî bixe da ku wateya wê bibînî û tomar bikî.';
  String get tapWordTip => _s ? 'دەست لە وشەیەکی دۆزراوە بدە بۆ بینینی واتاکەی' : 'Ji bo wateyê li peyveke dîtî bixe';
  String get draftMeaning => _s ? 'ئەم واتایە ڕەشنووسە و هێشتا پێداچوونەوەی بۆ دەکرێت.' : 'Ev wate reşnivîs e û hêj tê kontrolkirin.';
  String get removeWord => _s ? 'لابردن' : 'Rake';

  // ---------------------------------------------------------------- life skills
  String get lifeSkill => _s ? 'توانای ژیان' : 'Jêhatiya jiyanê';
  String get lifeSkills => _s ? 'تواناکانی ژیان' : 'Jêhatiyên jiyanê';
  String get whyItMatters => _s ? 'بۆچی گرنگە؟' : 'Çima girîng e?';
  String get howToPractise => _s ? 'چۆن ڕاهێنانی لەسەر بکەیت' : 'Çawa pê re bixebitî';
  String get sourceLabel => _s ? 'سەرچاوە' : 'Çavkanî';
  String shareSkill(String title) => _s
      ? '«$title»: یەکێک لە تواناکانی ژیان کە هەموومان پێویستمانە 💡 لە یاریی خەزێنە فێری بووم.\n#خەزێنە #تواناکانی_ژیان'
      : '"$title": yek ji jêhatiyên jiyanê ku em hemû hewce dikin 💡 Min di lîstika Xezêneyê de fêr bû.\n#Xezêne #JêhatiyênJiyanê';

  // ---------------------------------------------------------------- learn Kurdish
  String get learnKurdish => _s ? 'فێربوونی کوردی' : 'Fêrbûna Kurdî';
  String get learnShort => _s ? 'فێربوون' : 'Fêrbûn';
  String get learnIntro =>
      _s ? 'پیت بە پیت، وشە بە وشە. هەر وانەیەک تەواو بکەیت ئەستێرە وەردەگریت.' : 'Tîp bi tîp, peyv bi peyv. Ji bo her dersekê ku biqedînî stêrk werdigirî.';
  String lessonN(int i) => _s ? 'وانەی ${n(i)}' : 'Dersa $i';
  String get practice => _s ? 'ڕاهێنان' : 'Rahênan';
  String get startPractice => _s ? 'دەست بە ڕاهێنان بکە' : 'Dest bi rahênanê bike';
  String get nextCard => _s ? 'دواتر' : 'Pêşve';
  String get traceHint => _s ? 'ئەم وشەیە لەسەر بازنەی پیتەکان بنووسە' : 'Vê peyvê li ser çerxa tîpan binivîse';
  String get hiddenHint => _s ? 'ئەو وشەیە بنووسە کە ئەم واتایەی هەیە' : 'Peyva bi vê wateyê binivîse';
  String get lessonDone => _s ? 'وانەکە تەواو بوو!' : 'Ders qediya!';
  String get nextLesson => _s ? 'وانەی دواتر' : 'Dersa din';
  String get allLessons => _s ? 'هەموو وانەکان' : 'Hemû ders';
  String get lessonLocked => _s ? 'سەرەتا وانەی پێشوو تەواو بکە' : 'Pêşî dersa berê biqedîne';
  String get courseDone => _s ? 'هەموو وانەکانت تەواو کرد! دەستخۆش' : 'Te hemû ders qedandin! Destxweş';
  String get example => _s ? 'نموونە' : 'Mînak';
  String get otherScript => _s ? 'بە لاتینی' : 'Bi tîpên Soranî';
  String get letterShapes => _s ? 'شێوەکانی پیتەکە' : 'Tîpa mezin û biçûk';
  String get joinsNoNext => _s ? 'بە پیتی دواتر نالکێت' : '';
  String shareLesson(String title) => _s
      ? 'ئەمڕۆ لە خەزێنە فێری «$title» بووم 📚 تۆش وەرە فێری کوردی ببە!\n#فێربوونی_کوردی #خەزێنە'
      : 'Îro di Xezêneyê de «$title» hîn bûm 📚 Tu jî were Kurdî hîn bibe!\n#FêrbûnaKurdî #Xezêne';

  // ---------------------------------------------------------------- home tour
  String get tourNext => _s ? 'دواتر' : 'Pêşve';
  String get tourSkip => _s ? 'پەڕاندن' : 'Derbas bike';
  String get tourDone => _s ? 'تێگەیشتم' : 'Min fêm kir';
  String get tourHelp => _s ? 'ڕێنمایی' : 'Rêber';
  String get tourPlayT => _s ? 'یاری بکە' : 'Bilîze';
  String get tourPlayB => _s
      ? 'لێرەوە ئاستی دواتر دەست پێ بکە. پیتەکان بەیەکەوە ببەستە و وشەکانی خشتەکە بدۆزەوە.'
      : 'Asta din ji vir dest pê bike. Tîpan bi hev ve girê bide û peyvên xaçepirsê bibîne.';
  String get tourDailyT => _s ? 'پەندی ڕۆژ' : 'Gotina rojê';
  String get tourDailyB => _s
      ? 'هەموو ڕۆژێک دوو پەندی پێشینانی کوردی. لە ڕۆژژمێرەکەدا پەندە کۆنەکانیش دەدۆزیتەوە.'
      : 'Her roj du gotinên pêşiyan ên kurdî. Di salnameyê de gotinên berê jî hene.';
  String get tourLearnT => _s ? 'فێربوونی کوردی' : 'Fêrbûna Kurdî';
  String get tourLearnB => _s
      ? 'هەنگاو بە هەنگاو: پیتەکان، خوێندن، ڕێزمان و قسەی ڕۆژانە، لەگەڵ دەنگ و ڕاهێنان.'
      : 'Gav bi gav: tîp, xwendin, rêziman û axaftina rojane, bi deng û rahênanê.';
  String get tourGulcinT => _s ? 'گوڵچن' : 'Gulçin';
  String get tourGulcinB => _s
      ? 'شیعر و وتەی جوانی کوردی. بیخزێنە بۆ دانەی دواتر، دڵخوازەکانت هەڵبگرە و بیانبەخشە.'
      : 'Helbest û gotinên xweş ên kurdî. Bikişîne ji bo ya din, yên ku tu hez dikî tomar bike û parve bike.';
  String get tourEventT => _s ? 'دیاری ڕۆژانە' : 'Diyariya rojane';
  String get tourEventB => _s ? 'هەموو ڕۆژێک بگەڕێوە و دیارییەکەت وەربگرە.' : 'Her roj vegere û diyariya xwe bistîne.';
  String get tourJourneyT => _s ? 'گەشت' : 'Rêwîtî';
  String get tourJourneyB => _s
      ? 'نەخشەی شوێنەکانی کوردستان. هەر شوێنێک تەواو بکەیت، کارتپۆستاڵەکەی وەردەگریت.'
      : 'Nexşeya cihên Kurdistanê. Ji bo her cihê ku biqedînî, kartpostala wê werdigirî.';
  String get tourProfileT => _s ? 'پرۆفایل' : 'Profîl';
  String get tourProfileB => _s ? 'ئامار، وشەکانت و دەستکەوتەکانت.' : 'Statîstîk, peyvên te û serkeftinên te.';
  String get tourStoreT => _s ? 'فرۆشگا' : 'Firoşgeh';
  String get tourStoreB => _s ? 'ئەستێرە و یارمەتیدەر بۆ کاتێک گیر دەخۆیت.' : 'Stêrk û alîkar ji bo dema ku tu asê dimînî.';
  String get tourInfoT => _s ? 'زانیاری شوێن' : 'Agahiya cih';
  String get tourInfoB => _s ? 'مێژوو و چیرۆکی ئەو شوێنەی ئێستا تێیدایت.' : 'Dîrok û çîroka cihê ku tu niha lê yî.';
  String get tourAlbumT => _s ? 'کارتپۆستاڵەکان' : 'Kartpostal';
  String get tourAlbumB => _s ? 'کۆکراوەی کارتپۆستاڵەکانت. دەستی لێ بدە بۆ بینینیان.' : 'Berhevoka kartpostalên te. Ji bo dîtinê lê bixe.';

  // ---------------------------------------------------------------- Gulçin (poems and sayings)
  String get gulcin => _s ? 'گوڵچن' : 'Gulçin';
  String get gulcinSub => _s ? 'شیعر و وتەی جوان' : 'Helbest û gotinên xweş';
  String get filterAll => _s ? 'هەموو' : 'Hemû';
  String get filterPoems => _s ? 'شیعری کوردی' : 'Helbesta kurdî';
  String get filterModern => _s ? 'شاعیرانی نوێ' : 'Helbestvanên nû';
  String get filterProverbs => _s ? 'پەندی پێشینان' : 'Gotinên pêşiyan';
  String get filterSayings => _s ? 'وتەی ناوداران' : 'Gotinên navdaran';
  String get filterFavs => _s ? 'دڵخوازەکان' : 'Bijarte';
  String get swipeUp => _s ? 'بۆ دانەی دواتر بیخزێنە سەرەوە' : 'Ji bo ya din ber bi jor ve bikişîne';
  String get noFavsYet => _s ? 'هێشتا هیچت هەڵنەبژاردووە. دڵەکە دابگرە بۆ پاشەکەوتکردن.' : 'Te hîn tiştek hilnebijartiye. Ji bo tomarkirinê li dil bixe.';
  String get addedToFavs => _s ? 'خرایە ناو دڵخوازەکان' : 'Hat tomarkirin';
  String get gulcinComing => _s ? 'شیعر و وتەکان بەم زووانە دێن.' : 'Helbest û gotin di demeke nêzîk de tên.';
  String shareGulcin(String author) => _s
      ? '${author.isEmpty ? '' : '— $author\n'}لە گوڵچنی یاریی خەزێنە 🌸\n#خەزێنە #شیعری_کوردی'
      : '${author.isEmpty ? '' : '— $author\n'}Ji Gulçina lîstika Xezêneyê 🌸\n#Xezêne #HelbestaKurdî';

  // ---------------------------------------------------------------- knowledge challenge
  String get challenge => _s ? 'پێشبڕکێ' : 'Pêşbazî';
  String get challengeSub => _s ? 'زانیاریی کوردی و جیهانی' : 'Zanîna kurdî û cîhanî';
  String get tourChallengeT => _s ? 'پێشبڕکێی زانیاری' : 'Pêşbaziya zanînê';
  String get tourChallengeB => _s
      ? 'وتە، شوێن، مێژوو، نووسەر و داهێنان. وەڵامەکە بە بەستنەوەی پیتەکان بنووسە. هەر کاتێک بگەڕێیتەوە لە هەمان شوێن دەست پێ دەکەیتەوە.'
      : 'Gotin, cih, dîrok, nivîskar û dahênan. Bersivê bi girêdana tîpan binivîse. Her dem tu vegerî, ji heman cihî dest pê dikî.';
  String challengeStep(int n, int total) => _s ? 'هەنگاوی ${this.n(n)} لە ${this.n(total)}' : 'Gava $n ji $total';
  String get challengeHow => _s ? 'وەڵامەکە بە بەستنەوەی پیتەکان بنووسە' : 'Bersivê bi girêdana tîpan binivîse';
  String get didYouKnow => _s ? 'دەتزانی؟' : 'Te dizanî?';
  String get challengeEasy => _s ? 'ئاسان' : 'Hêsan';
  String get challengeMedium => _s ? 'مامناوەند' : 'Navîn';
  String get challengeHard => _s ? 'قورس' : 'Dijwar';
  String get backToCurrentStep => _s ? 'گەڕانەوە بۆ هەنگاوی ئێستا' : 'Vegere gava niha';
  String get nextStep => _s ? 'هەنگاوی دواتر' : 'Gava din';
  String get challengeAllDone => _s ? 'هەموو هەنگاوەکانت تەواو کرد! ئافەرین.' : 'Te hemû gav qedandin! Aferîn.';
  String get challengeEmpty => _s ? 'پرسیارەکان بەم زووانە دێن.' : 'Pirs di demeke nêzîk de tên.';
  String get challengeHintCost => _s ? 'هەر یارمەتییەک خەڵاتەکە کەم دەکاتەوە' : 'Her alîkarî xelatê kêm dike';
  String challengeMilestone(int n) => _s ? '${this.n(n)} هەنگاو! خەڵاتی زیادە' : '$n gav! Xelata zêde';
  String shareChallenge() =>
      _s ? 'دەتوانیت وەڵامی ئەم پرسیارە بدەیتەوە؟ 🤔\nلە یاریی خەزێنە\n#خەزێنە' : 'Tu dikarî bersiva vê pirsê bidî? 🤔\nJi lîstika Xezêneyê\n#Xezêne';
  String challengeCat(String c) => switch (c) {
    'place' => _s ? 'شوێن' : 'Cih',
    'history' => _s ? 'مێژوو' : 'Dîrok',
    'person' => _s ? 'کەسایەتی' : 'Kesayetî',
    'author' => _s ? 'نووسەر' : 'Nivîskar',
    'book' => _s ? 'کتێب' : 'Pirtûk',
    'science' => _s ? 'زانست' : 'Zanist',
    'nature' => _s ? 'سروشت' : 'Xweza',
    'quote' => _s ? 'ئەم وتەیە هی کێیە؟' : 'Ev gotin a kê ye?',
    'space' => _s ? 'ئاسمان و ئەستێرە' : 'Asîman û stêrk',
    'body' => _s ? 'لەشی مرۆڤ' : 'Laşê mirov',
    'tech' => _s ? 'تەکنەلۆژیا و داهێنان' : 'Teknolojî û dahênan',
    'geo' => _s ? 'وڵات و جوگرافیا' : 'Welat û erdnîgarî',
    'food' => _s ? 'خواردن و میوە' : 'Xwarin û fêkî',
    'mind' => _s ? 'دەروون و ڕەفتار' : 'Derûn û tevger',
    _ => _s ? 'کەلتوور' : 'Çand',
  };

  // ---------------------------------------------------------------- proverbs & sharing
  String get proverbTitle => _s ? 'پەندی پێشینان' : 'Gotinên pêşiyan';
  String get proverbClue => _s ? 'ڕێنمایی' : 'Nîşan';
  String get proverbHowTo => _s
      ? 'پیتەکان بەیەکەوە ببەستە بۆ دۆزینەوەی وشەکانی پەندەکە. دەست لە هەر وشەیەک بدە بۆ هەڵبژاردنی.'
      : 'Tîpan bi hev ve girê bide da ku peyvên gotinê bibînî. Ji bo hilbijartinê li peyvekê bixe.';
  String get proverbSolved => _s ? 'ئافەرین! پەندەکەت دۆزییەوە' : 'Aferîn! Te gotin dît';
  String get continueGame => _s ? 'درێژە بە یارییەکە بدە' : 'Lîstikê bidomîne';
  String get moreProverbs => _s ? 'پەندی تر' : 'Gotinên din';
  String proverbNumber(int n) => _s ? 'پەندی ${KurdishText.number(n, Dialect.sorani)}' : 'Gotin $n';
  String get earlierProverbs => _s ? 'پەندی ڕۆژانی پێشوو' : 'Gotinên rojên berê';
  String get today => _s ? 'ئەمڕۆ' : 'Îro';
  String get dailyAllDone => _s ? 'هەردوو پەندی ئەمڕۆت دۆزییەوە!' : 'Te herdu gotinên îro dîtin!';
  String get archiveHint => _s
      ? 'پەندەکانی ئەمڕۆ بدۆزەرەوە. ئەو ڕۆژانەی پێشتر دۆزیوتەوە لە ڕۆژژمێرەکەدا دەتوانیت دووبارە بیانبینیتەوە.'
      : 'Gotinên îro bibîne. Rojên ku te berê dîtine, dikarî di salnameyê de dîsa bibînî.';
  String get seeProverb => _s ? 'پەندی ئەمڕۆ ببینە' : 'Gotina îro bibîne';
  String get askFriends => _s ? 'پرسیار لە هاوڕێکانت بکە' : 'Ji hevalan bipirse';
  String get captionCopied => _s ? 'نووسینەکە کۆپی کرا، دەتوانیت لە پۆستەکەتدا دایبنێیت' : 'Nivîs hat kopîkirin, tu dikarî di posta xwe de bi kar bînî';
  String sharePlace(String place) => _s ? 'لە یاری خەزێنەدا گەیشتمە $place 🌄 تۆش وەرە!' : 'Ez di lîstika Xezêneyê de gihîştim $place 🌄 Tu jî were!';
  String get tapToView => _s ? 'بۆ بینینی وێنەکە دەستی لێ بدە' : 'Ji bo dîtina wêneyê lê bixe';
  String get shareBrand => _s ? 'خەزێنە • یاری وشەی کوردی' : 'Xezêne • Lîstika peyvên kurdî';
  String shareStuckLevel(int level) => _s
      ? 'لە ئاستی ${n(level)}ی یاریی خەزێنە گیرم خواردووە! 🤔 دەتوانیت یارمەتیم بدەیت؟ کام وشەیە؟\n#خەزێنە #کوردی #وشەی_کوردی'
      : 'Ez di asta ${n(level)}an a lîstika Xezêneyê de asê mam! 🤔 Tu dikarî alîkariya min bikî? Kîjan peyv e?\n#Xezêne #Kurdî #PeyvênKurdî';
  String shareLevelDone(int level) => _s
      ? 'ئاستی ${n(level)}ی خەزێنەم تەواو کرد! 🎉 تۆش دەتوانیت؟\n#خەزێنە #کوردی'
      : 'Min asta ${n(level)}an a Xezêneyê qedand! 🎉 Tu jî dikarî?\n#Xezêne #Kurdî';
  String get shareStuckProverb => _s
      ? 'ئەم پەندە کوردییە چییە؟ 🤔 یارمەتیم بدە بیدۆزمەوە!\n#پەندی_پێشینان #خەزێنە #کوردی'
      : 'Ev gotina pêşiyan çi ye? 🤔 Alîkariya min bike ku bibînim!\n#GotinênPêşiyan #Xezêne #Kurdî';
  String shareSolvedProverb(String text) => _s
      ? 'پەندی ئەمڕۆم دۆزییەوە: «$text» 🎉 تۆش تاقی بکەرەوە!\n#پەندی_پێشینان #خەزێنە'
      : 'Min gotina îro dît: «$text» 🎉 Tu jî biceribîne!\n#GotinênPêşiyan #Xezêne';
  String get play => _s ? 'یاری بکە' : 'Bilîze';
  String daysStreak(int d) => _s ? '${n(d)} ڕۆژ' : '${n(d)} roj';
  String get monthlyTrophies => _s ? 'خەڵاتەکانی مانگ' : 'Xelatên mehê';
  List<String> get weekdaysShort => _s ? const ['د', 'س', 'چ', 'پ', 'ھ', 'ش', 'ی'] : const ['Dş', 'Sş', 'Çş', 'Pş', 'În', 'Ş', 'Yş'];

  // ---------------------------------------------------------------- daily event
  String eventName(int weekday) {
    // DateTime.weekday: 1 = Monday ... 7 = Sunday
    const sor = ['دووشەممەی دڵخۆش', 'سێشەممەی گوڵاڵە', 'چوارشەممەی سوور', 'پێنجشەممەی بولبول', 'هەینیی زێڕین', 'شەممەی نەورۆز', 'یەکشەممەی چیا'];
    const kmr = ['Duşema Dilxweş', 'Sêşema Gulalan', 'Çarşema Sor', 'Pêncşema Bilbilan', 'Îna Zêrîn', 'Şemiya Newrozê', 'Yekşema Çiyayan'];
    return (_s ? sor : kmr)[(weekday - 1) % 7];
  }

  String get eventDesc => _s ? 'ئەمڕۆ ئاست تەواو بکە و دیاری جوان وەربگرە!' : 'Îro astan temam bike û diyariyên xweşik bistîne!';
  String eventGoal(int k) => _s ? '${n(k)} ئاست تەواو بکە' : '${n(k)} astan temam bike';
  String get eventDone => _s ? 'ئەرکەکەت تەواو کرد، بەردەوامبە بۆ خەڵاتی زیاتر!' : 'Te erk temam kir, ji bo xelatên zêdetir berdewam bike!';
  String get collectPrize => _s ? 'دەتوانیت خەڵاتەکەت وەربگریت!' : 'Tu dikarî xelata xwe bistînî!';

  // ---------------------------------------------------------------- rate
  String get rateTitle => _s ? 'چێژ لە خەزێنە دەبینیت؟' : 'Tu ji Xezêneyê hez dikî?';
  String get rate => _s ? 'هەڵسەنگاندن' : 'Binirxîne';
  String get later => _s ? 'دواتر' : 'Paşê';
  String get thanks => _s ? 'زۆر سوپاس!' : 'Gelek spas!';

  // ---------------------------------------------------------------- sponsor
  String get sponsoredBadge => _s ? 'شوێنی ڕیکلام' : 'CIHÊ REKLAMÊ';
  String get sampleAdBadge => _s ? 'نموونە: ڕیکلامی تۆ لێرە' : 'Mînak: reklama te li vir';
  String get sampleAdNote => _s
      ? 'ڕیکلامەکەت بەم شێوەیە بە شاشەی تەواو نیشانی هەزاران یاریکەر دەدرێت: وێنە، دەق و دوگمەکانی خۆت.'
      : 'Reklama te wiha li ser tevahiya ekranê ji hezaran lîstikvanan re tê nîşandan: wêne, nivîs û bişkokên te.';
  String get sponsorHeadline => _s ? 'شوێنی ڕیکلامەکەت لێرەیە!' : 'Cihê reklama te li vir e!';
  String get sponsorBody => _s
      ? 'بزنس، فرۆشگا یان بۆنەکەت بە هەزاران یاریکەری کورد بناسێنە لە کوردستان و دەرەوەی وڵات.'
      : 'Karsazî, firoşgeh an çalakiya xwe bi hezaran lîstikvanên kurd li Kurdistanê û diyasporayê bide nasîn.';
  String get contactWhatsApp => _s ? 'پەیوەندی لە واتسئەپ' : 'Têkilî bi WhatsAppê';
  String get contactEmail => _s ? 'ناردنی ئیمەیڵ' : 'E-nameyê bişîne';
  String get skip => _s ? 'پەڕاندن' : 'Derbas bike';
  String get whatsappPrefill => _s
      ? 'سڵاو، دەمەوێت زانیاری وەربگرم دەربارەی دانانی ڕیکلام لە یاری خەزێنە.'
      : 'Silav, ez dixwazim derbarê danîna reklamê di lîstika Xezêneyê de agahî bistînim.';
  String get adBreak => _s ? 'ڕیکلام' : 'Reklam';
  String get adPlaceholder => _s ? 'ڕیکلامێکی تاقیکاری…' : 'Reklameke ceribandinê…';

  // ---- music
  String get musicPick => _s ? 'هەڵبژاردنی مۆسیقا' : 'Muzîkê hilbijêre';
  String get musicAuto => _s ? 'خۆکار (بەپێی شوێن)' : 'Xweber (li gorî cih)';
  String trackName(String id) {
    switch (id) {
      case 'ambient_1':
        return _s ? 'قەڵا' : 'Keleh';
      case 'ambient_2':
        return _s ? 'کاروان' : 'Karwan';
      case 'mountain':
        return _s ? 'چیا' : 'Çiya';
      case 'meadow':
        return _s ? 'مێرگ' : 'Mêrg';
      case 'govend':
        return _s ? 'گۆڤەند' : 'Govend';
      case 'festival':
        return _s ? 'جەژن' : 'Cejn';
      case 'poet':
        return _s ? 'شیعر' : 'Helbest';
      default:
        return musicAuto;
    }
  }

  // ---------------------------------------------------------------- Pîşe (careers)
  String get pishe => _s ? 'پیشە' : 'Pîşe';
  String get pisheSub => _s ? 'جیهانی کار و پیشەکان' : 'Cîhana kar û pîşeyan';
  String get pisheIntro => _s
      ? 'هەزاران پیشە لە هەموو جیهان: چی دەکەن، چی پێویستە، چۆن فێری دەبیت و لە کوێ کار دەدۆزیتەوە. هەموو پیشەیەک بۆ ژن و پیاوە.'
      : 'Bi hezaran pîşe ji hemû cîhanê: çi dikin, çi pêwîst e, tu çawa hîn dibî û li ku kar dibînî. Her pîşe ji bo jin û mêran e.';
  String get tourPisheT => _s ? 'پیشە: جیهانی کار' : 'Pîşe: cîhana kar';
  String get tourPisheB => _s
      ? 'هەزاران پیشەی جیهانی بە کوردی و ئینگلیزی، لەگەڵ ڕێگای فێربوون و دۆزینەوەی کار. ئەوانەی بەدڵتن پاشەکەوت بکە.'
      : 'Bi hezaran pîşeyên cîhanî bi kurdî û îngilîzî, bi rêyên fêrbûn û dîtina kar. Yên ku tu hez dikî tomar bike.';
  String get pisheNudge => _s ? 'نوێ! پیشەیەک بدۆزەرەوە کە کەس پێی نەگوتوویت 👀' : 'Nû! Pîşeyeke ku kesî ji te re negotiye bibîne 👀';
  String get pisheNudge2 => _s ? 'دەزانیت هەزاران پیشەی نوێ لە جیهاندا هەن؟ لێرە ببینە' : 'Tu dizanî bi hezaran pîşeyên nû li cîhanê hene? Li vir binêre';
  String get pisheSearch => _s ? 'گەڕان بە کوردی یان ئینگلیزی…' : 'Bi kurdî an îngilîzî bigere…';
  String get pisheCategories => _s ? 'بەشەکان' : 'Beş';
  String get pisheAll => _s ? 'هەموو' : 'Hemû';
  String get pisheSaved => _s ? 'پاشەکەوتکراو' : 'Tomarkirî';
  String get pisheRemote => _s ? 'ئۆنلاین' : 'Online';
  String get pisheNew => _s ? 'دەرفەتی نوێ' : 'Derfeta nû';
  String get pisheGrowing => _s ? 'گەشەی خێرا' : 'Mezinbûna bilez';
  String get pisheRecent => _s ? 'دوایین بینراو' : 'Yên dawî';
  String get pisheOutdoor => _s ? 'لە دەرەوە' : 'Li derve';
  String careersN(int v) => _s ? '${n(v)} پیشە' : '${n(v)} pîşe';
  String titlesN(int v) => _s ? '${n(v)} ناوی کار' : '${n(v)} navên kar';
  String get pisheStatCareers => _s ? 'پیشەی سەرەکی' : 'Pîşeyên sereke';
  String get pisheStatTitles => _s ? 'ناوی کار' : 'Navên kar';
  String get pisheStatCats => _s ? 'بەش' : 'Beş';
  String get pisheNoResults => _s ? 'هیچ نەدۆزرایەوە. وشەیەکی تر تاقی بکەرەوە، بە ئینگلیزیش.' : 'Tiştek nehat dîtin. Peyveke din biceribîne, bi îngilîzî jî.';
  String get pisheSearching => _s ? 'گەڕان لە هەموو ناوەکاندا…' : 'Di hemû navan de tê gerîn…';
  String get pisheNoSaved => _s
      ? 'هێشتا هیچ پیشەیەکت پاشەکەوت نەکردووە. لە لاپەڕەی هەر پیشەیەک دڵەکە دابگرە.'
      : 'Te hîn tu pîşe tomar nekiriye. Li rûpela her pîşeyekê li dil bixe.';
  String get pisheWhat => _s ? 'ئەم کارە چییە؟' : 'Ev kar çi ye?';
  String get pisheDuties => _s ? 'بەرپرسیارێتییە سەرەکییەکان' : 'Berpirsiyariyên sereke';
  String get pisheTasksEn => _s ? 'ئەرکەکان بە ئینگلیزی' : 'Erk bi îngilîzî';
  String get pisheSkills => _s ? 'تواناکانی پێویست' : 'Jêhatiyên pêwîst';
  String get pisheKnowledge => _s ? 'زانیاری پێویست' : 'Zanîna pêwîst';
  String get pisheStyles => _s ? 'سیفەتە کەسییەکان' : 'Taybetmendiyên kesane';
  String get pisheSuits => _s ? 'گونجاوە بۆ' : 'Guncaw e ji bo';
  String get pisheEducation => _s ? 'خوێندنی باو' : 'Xwendina asayî';
  String get pishePrep => _s ? 'ئامادەکاری' : 'Amadekarî';
  String get pisheFuture => _s ? 'داواکاری لە داهاتوودا' : 'Daxwaza pêşerojê';
  /// [pct] is the signed change; [abs] is its size already written in the
  /// dialect's digits. Sorani says the direction in words, so no + or - sign
  /// has to survive right-to-left layout.
  String pisheGrowthNote(int pct, String abs) => _s
      ? 'گۆڕانی ژمارەی کار ٢٠٢٤–٢٠٣٤: ${pct == 0 ? 'بێ گۆڕان' : '${pct > 0 ? 'زیادبوونی' : 'کەمبوونەوەی'} $abs٪'} (داتای ئەمریکا، وەک نیشانەیەکی جیهانی)'
      : 'Guherîna hejmara karan 2024–2034: ${pct == 0 ? 'bê guherîn' : '${pct > 0 ? '+' : '−'}$abs%'} (daneyên Amerîkayê, wek nîşaneyeke cîhanî)';
  String growthLabel(int b) => switch (b) {
    1 => _s ? 'کەم دەبێتەوە' : 'Kêm dibe',
    2 => _s ? 'جێگیر' : 'Sabît',
    3 => _s ? 'گەشەی ئاسایی' : 'Mezinbûna asayî',
    4 => _s ? 'گەشەی خێرا' : 'Mezinbûna bilez',
    5 => _s ? 'گەشەی زۆر خێرا' : 'Mezinbûna pir bilez',
    _ => _s ? 'نەزانراو' : 'Nediyar',
  };
  String get pisheTech => _s ? 'ئامراز و بەرنامەکان (بە ئینگلیزی)' : 'Amûr û bername (bi îngilîzî)';
  String get pisheLearn => _s ? 'چۆن فێری ببم؟' : 'Ez çawa hîn bibim?';
  String get pishePro => _s ? 'چۆن پسپۆڕ ببم؟' : 'Ez çawa pispor bibim?';
  String get pisheFind => _s ? 'لە کوێ کار بدۆزمەوە؟' : 'Li ku kar bibînim?';
  String pisheStrengthen(String list) => _s ? 'ئەم توانایانە بەهێز بکە: $list.' : 'Van jêhatiyan xurt bike: $list.';
  String pisheSearchTip(String en) => _s ? 'لە YouTube بگەڕێ بۆ: «\u2066$en course\u2069»' : 'Li YouTube bigere: «$en course»';
  String get pisheOtherTitles => _s ? 'ناوەکانی تری ئەم کارە' : 'Navên din ên vî karî';
  String get pisheOtherTitlesEn => _s ? 'ناوی تر بە ئینگلیزی' : 'Navên din bi îngilîzî';
  String pisheMoreTitles(int v) => _s ? '+ ${n(v)} ناوی تر' : '+ ${n(v)} navên din';
  String get pisheCopy => _s ? 'کۆپی' : 'Kopî';
  String get pisheCopyKu => _s ? 'کۆپی کوردی' : 'Kurdî kopî bike';
  String get pisheCopyEn => _s ? 'کۆپی ئینگلیزی' : 'Îngilîzî kopî bike';
  String get pisheCopyBoth => _s ? 'کۆپی هەردووکیان' : 'Herduyan kopî bike';
  String get pisheCopied => _s ? 'کۆپی کرا' : 'Hat kopîkirin';
  String get pisheWebSearch => _s ? 'گەڕان لە ئینتەرنێت' : 'Li înternetê bigere';
  String get pisheSavedToast => _s ? 'پاشەکەوت کرا' : 'Hat tomarkirin';
  String get pisheRemovedToast => _s ? 'لابرا لە پاشەکەوتکراوەکان' : 'Ji tomarkiriyan hat rakirin';
  String pisheCareerOf(String career) => _s ? 'بەشێکە لە: $career' : 'Beşek ji: $career';
  String get pisheShowMore => _s ? 'زیاتر' : 'Zêdetir';
  String get pisheShowLess => _s ? 'کەمتر' : 'Kêmtir';
  String get pisheEnglishOnly => _s
      ? 'وەرگێڕانی کوردی ئەم بەشە بەم زووانە دێت. وەسفی ئینگلیزی:'
      : 'Wergera kurdî ya vê beşê di nêz de tê. Danasîna îngilîzî:';
  String get pisheSource => _s
      ? 'سەرچاوە: بنکەی داتای O*NET 30 (وەزارەتی کاری ئەمریکا، CC BY 4.0) و پێشبینییەکانی BLS؛ وەرگێڕان و کورتکردنەوە بە کوردی لەلایەن خەزێنە.'
      : 'Çavkanî: Danegeha O*NET 30 (Wezareta Karê ya Amerîkayê, CC BY 4.0) û pêşbîniyên BLS; werger û kurtkirina kurdî ji aliyê Xezêneyê ve.';
  String get pisheTagRemote => _s ? 'دەکرێت ئۆنلاین بکرێت' : 'Dikare online bibe';
  String get pisheTagNew => _s ? 'دەرفەتی نوێ' : 'Derfeta nû';
  String get pisheTagOutdoor => _s ? 'کار لە دەرەوە' : 'Karê li derve';
  String get pisheShare => _s ? 'ناردن بۆ هاوڕێ' : 'Ji hevalan re bişîne';
  String pisheShareText(String ku, String en) => _s
      ? '$ku ($en)\nئەم پیشەیەم لە بەشی «پیشە»ی یاریی خەزێنە دۆزییەوە 💼\n#خەزێنە #پیشە'
      : '$ku ($en)\nMin ev pîşe di beşa «Pîşe» ya lîstika Xezêneyê de dît 💼\n#Xezêne #Pîşe';
}
