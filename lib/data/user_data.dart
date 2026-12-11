import 'dart:convert';

import '../core/l10n/dialect.dart';

/// Mid-level autosave.
class ActiveLevel {
  ActiveLevel({required this.n, Set<String>? solved, Set<String>? revealed, List<String>? bonus, this.birdCell})
    : solved = solved ?? {},
      revealed = revealed ?? {},
      bonus = bonus ?? [];

  factory ActiveLevel.fromJson(Map<String, dynamic> j) => ActiveLevel(
    n: j['n'] as int,
    solved: ((j['solved'] as List?) ?? []).cast<String>().toSet(),
    revealed: ((j['revealed'] as List?) ?? []).cast<String>().toSet(),
    bonus: ((j['bonus'] as List?) ?? []).cast<String>(),
    birdCell: j['bird'] as String?,
  );

  int n;
  Set<String> solved;
  Set<String> revealed;
  List<String> bonus;
  String? birdCell;

  Map<String, dynamic> toJson() => {'n': n, 'solved': solved.toList(), 'revealed': revealed.toList(), 'bonus': bonus, 'bird': birdCell};
}

/// Independent progress per dialect.
class DialectProgress {
  DialectProgress();

  factory DialectProgress.fromJson(Map<String, dynamic> j) => DialectProgress()
    ..level = j['level'] as int? ?? 1
    ..bonusJar = j['bonusJar'] as int? ?? 0
    ..active = j['active'] == null ? null : ActiveLevel.fromJson(j['active'] as Map<String, dynamic>)
    ..daily = j['daily'] == null ? null : ActiveLevel.fromJson(j['daily'] as Map<String, dynamic>)
    ..dailyDate = j['dailyDate'] as String?
    ..postcards = ((j['postcards'] as List?) ?? []).cast<String>().toSet()
    ..introsSeen = ((j['introsSeen'] as List?) ?? []).cast<String>().toSet()
    ..dailyDates = ((j['dailyDates'] as List?) ?? []).cast<String>().toSet()
    // before two proverbs a day, a solved day meant its first proverb
    ..proverbsSolved = ((j['proverbsSolved'] as List?) ?? [for (final k in (j['dailyDates'] as List? ?? [])) '$k#0']).cast<String>().toSet()
    ..learnDone = ((j['learnDone'] as List?) ?? []).cast<String>().toSet()
    ..gulcinFav = ((j['gulcinFav'] as List?) ?? []).cast<String>().toSet()
    ..gulcinAt = ((j['gulcinAt'] as Map?) ?? {}).cast<String, String>()
    ..challengeAt = j['challengeAt'] as int? ?? 0
    ..wordsFound = j['wordsFound'] as int? ?? 0
    ..bonusFound = j['bonusFound'] as int? ?? 0
    ..birds = j['birds'] as int? ?? 0
    ..chestsOpened = j['chestsOpened'] as int? ?? 0;

  int level = 1;
  int bonusJar = 0;
  ActiveLevel? active;
  ActiveLevel? daily;
  String? dailyDate;
  Set<String> postcards = {};
  Set<String> introsSeen = {};

  /// Days with at least one proverb solved (streaks and monthly trophies).
  Set<String> dailyDates = {};

  /// Solved proverbs as "yyyy-mm-dd#slot".
  Set<String> proverbsSolved = {};

  /// Finished "Learn Kurdish" lessons (lesson ids).
  Set<String> learnDone = {};

  /// Favourite Gulçin items (ids).
  Set<String> gulcinFav = {};

  /// Last Gulçin item read in each category (category -> item id), so reading resumes there.
  Map<String, String> gulcinAt = {};

  /// Challenge steps solved so far; the next step to play has this index.
  int challengeAt = 0;
  int wordsFound = 0;
  int bonusFound = 0;
  int birds = 0;
  int chestsOpened = 0;

  Map<String, dynamic> toJson() => {
    'level': level,
    'bonusJar': bonusJar,
    'active': active?.toJson(),
    'daily': daily?.toJson(),
    'dailyDate': dailyDate,
    'postcards': postcards.toList(),
    'introsSeen': introsSeen.toList(),
    'dailyDates': dailyDates.toList(),
    'proverbsSolved': proverbsSolved.toList(),
    'learnDone': learnDone.toList(),
    'gulcinFav': gulcinFav.toList(),
    'gulcinAt': gulcinAt,
    'challengeAt': challengeAt,
    'wordsFound': wordsFound,
    'bonusFound': bonusFound,
    'birds': birds,
    'chestsOpened': chestsOpened,
  };
}

/// Whole persisted player document. Currency, entitlements and settings are shared
/// across dialects; level progress is independent per dialect.
class UserData {
  UserData();

  factory UserData.fromJson(Map<String, dynamic> j) {
    final u = UserData()
      ..dialect = j['dialect'] == null ? null : Dialect.fromName(j['dialect'] as String)
      ..stars = j['stars'] as int? ?? 100
      ..gems = j['gems'] as int? ?? 20
      ..hints = j['hints'] as int? ?? 2
      ..hammers = j['hammers'] as int? ?? 1
      ..rockets = j['rockets'] as int? ?? 0
      ..adFree = j['adFree'] as bool? ?? false
      ..sfx = j['sfx'] as bool? ?? true
      ..music = j['music'] as bool? ?? true
      ..musicTrack = j['musicTrack'] as String? ?? 'auto'
      ..haptics = j['haptics'] as bool? ?? true
      // reminders are on by default; before v2 the switch defaulted to off and nobody turned it on
      ..reminder = j['reminderV2'] == true ? (j['reminder'] as bool? ?? true) : true
      ..notifAsked = j['notifAsked'] as bool? ?? false
      ..nickname = j['nickname'] as String?
      ..avatar = j['avatar'] as int? ?? 0
      ..welcomeClaimed = j['welcomeClaimed'] as bool? ?? false
      ..toursSeen = ((j['toursSeen'] as List?) ?? []).cast<String>().toSet()
      ..rated = j['rated'] as bool? ?? false
      ..tutorials = ((j['tutorials'] as List?) ?? []).cast<String>().toSet()
      ..skillsSeen = ((j['skillsSeen'] as List?) ?? []).cast<String>()
      ..learnWords = ((j['learnWords'] as List?) ?? []).cast<String>()
      ..pisheFav = ((j['pisheFav'] as List?) ?? []).cast<String>()
      ..pisheRecent = ((j['pisheRecent'] as List?) ?? []).cast<String>()
      ..pisheOpened = j['pisheOpened'] as bool? ?? false
      ..pisheNudges = j['pisheNudges'] as int? ?? 0
      ..pisheNudgeDay = j['pisheNudgeDay'] as String?
      ..myMeanings = {for (final e in ((j['myMeanings'] as Map?) ?? {}).entries) e.key as String: (e.value as Map).cast<String, String>()}
      ..mysteryReadyAt = (j['mysteryReadyAt'] as List?)?.cast<int>() ?? []
      ..eventDate = j['eventDate'] as String?
      ..eventLevels = j['eventLevels'] as int? ?? 0
      ..eventClaimed = j['eventClaimed'] as int? ?? 0
      ..levelsSinceAd = j['levelsSinceAd'] as int? ?? 0
      ..levelsSinceSponsor = j['levelsSinceSponsor'] as int? ?? 0
      ..sponsorGap = j['sponsorGap'] as int? ?? 0
      ..levelsSinceSkill = j['levelsSinceSkill'] as int? ?? 0
      ..skillGap = j['skillGap'] as int? ?? 0
      ..lastInterruptMs = j['lastInterruptMs'] as int? ?? 0
      ..totalLevels = j['totalLevels'] as int? ?? 0;
    final p = (j['progress'] as Map<String, dynamic>?) ?? {};
    for (final d in Dialect.values) {
      final pj = p[d.name];
      if (pj != null) u.progress[d] = DialectProgress.fromJson(pj as Map<String, dynamic>);
    }
    return u;
  }

  Dialect? dialect;
  int stars = 100;
  int gems = 20;
  int hints = 2;
  int hammers = 1;
  int rockets = 0;
  bool adFree = false;
  bool sfx = true;
  bool music = true;

  /// Background music: 'auto' (follows the place's category) or a track id from AudioService.tracks.
  String musicTrack = 'auto';
  bool haptics = true;
  bool reminder = true;

  /// The notification permission prompt was shown once (Android 13+).
  bool notifAsked = false;
  String? nickname;
  int avatar = 0;
  bool welcomeClaimed = false;

  /// Home features the guided tour has already introduced.
  Set<String> toursSeen = {};
  bool rated = false;
  Set<String> tutorials = {};

  /// Life-skill cards already shown, in order (shared by both dialects).
  List<String> skillsSeen = [];

  /// Words saved to learn later, as `dialect:WORD`, newest last.
  List<String> learnWords = [];

  /// Pîşe (careers): saved careers as `careerId` or `careerId|English job title`, newest last.
  List<String> pisheFav = [];

  /// Pîşe: careers opened lately, newest last (at most 30).
  List<String> pisheRecent = [];

  /// Pîşe was opened at least once; until then the home screen keeps pointing at it.
  bool pisheOpened = false;

  /// How many times the home screen reminded the player of Pîşe, and on which day last.
  int pisheNudges = 0;
  String? pisheNudgeDay;

  /// Meanings the player wrote themselves ("dialect:WORD" -> {ku, alt, en}); shown instead of the bundled ones.
  Map<String, Map<String, String>> myMeanings = {};

  /// Ready times (epoch ms) of unopened mystery boxes.
  List<int> mysteryReadyAt = [];

  String? eventDate;
  int eventLevels = 0;
  int eventClaimed = 0;

  int levelsSinceAd = 0;
  int levelsSinceSponsor = 0;

  /// Random number of levels until the next full-screen ad / life-skill card (0 = not drawn yet).
  int sponsorGap = 0;
  int levelsSinceSkill = 0;
  int skillGap = 0;
  int lastInterruptMs = 0;
  int totalLevels = 0;

  final Map<Dialect, DialectProgress> progress = {};

  DialectProgress prog(Dialect d) => progress.putIfAbsent(d, DialectProgress.new);

  Map<String, dynamic> toJson() => {
    'dialect': dialect?.name,
    'stars': stars,
    'gems': gems,
    'hints': hints,
    'hammers': hammers,
    'rockets': rockets,
    'adFree': adFree,
    'sfx': sfx,
    'music': music,
    'musicTrack': musicTrack,
    'haptics': haptics,
    'reminder': reminder,
    'reminderV2': true,
    'notifAsked': notifAsked,
    'nickname': nickname,
    'avatar': avatar,
    'welcomeClaimed': welcomeClaimed,
    'toursSeen': toursSeen.toList(),
    'rated': rated,
    'tutorials': tutorials.toList(),
    'skillsSeen': skillsSeen,
    'learnWords': learnWords,
    'myMeanings': myMeanings,
    'pisheFav': pisheFav,
    'pisheRecent': pisheRecent,
    'pisheOpened': pisheOpened,
    'pisheNudges': pisheNudges,
    'pisheNudgeDay': pisheNudgeDay,
    'mysteryReadyAt': mysteryReadyAt,
    'eventDate': eventDate,
    'eventLevels': eventLevels,
    'eventClaimed': eventClaimed,
    'levelsSinceAd': levelsSinceAd,
    'levelsSinceSponsor': levelsSinceSponsor,
    'sponsorGap': sponsorGap,
    'levelsSinceSkill': levelsSinceSkill,
    'skillGap': skillGap,
    'lastInterruptMs': lastInterruptMs,
    'totalLevels': totalLevels,
    'progress': {for (final e in progress.entries) e.key.name: e.value.toJson()},
  };

  UserData copy() => UserData.fromJson(jsonDecode(jsonEncode(toJson())) as Map<String, dynamic>);
}
