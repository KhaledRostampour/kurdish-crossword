import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/dialect.dart';

/// "Come back" reminders as local notifications, each about a different part of the game
/// (proverbs, Gulçin, Learn, the challenge, Pîşe careers, the current place, gift boxes). Re-armed on every
/// launch and when the app goes to the background. Nothing leaves the phone.
class ReminderService {
  static const days = 7;
  static const _base = 7100;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (kIsWeb || _ready) return;
    try {
      tzdata.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
      } catch (_) {
        // unknown zone name: keep UTC, the reminder still comes once a day
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_peyvistan'),
          iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Reminders unavailable: $e');
    }
  }

  /// Android 13+ asks the player once; returns whether notifications are allowed.
  Future<bool> requestPermission() async {
    await init();
    if (!_ready) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) return await android.requestNotificationsPermission() ?? false;
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      return await ios?.requestPermissions(alert: true, sound: true) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Re-arms every reminder: three a day for the next [days] days (morning proverbs or Gulçin,
  /// midday Learn / challenge, evening place or streak), plus one when the next gift box opens.
  /// Slots closer than two hours to now are skipped, so a player who just closed the app is
  /// not called straight back.
  Future<void> reschedule({required bool enabled, required Dialect dialect, ReminderContext ctx = const ReminderContext()}) async {
    await init();
    if (!_ready) return;
    try {
      for (var i = 0; i < 32; i++) {
        await _plugin.cancel(id: _base + i);
      }
      await _plugin.cancel(id: _giftId);
      if (!enabled) return;
      final now = tz.TZDateTime.now(tz.local);
      final details = _details(dialect);
      final today = tz.TZDateTime(tz.local, now.year, now.month, now.day);
      final epoch = tz.TZDateTime(tz.local, 2026);
      var id = _base;
      for (var day = 0; day <= days; day++) {
        for (var slot = 0; slot < slots.length; slot++) {
          final at = today.add(Duration(days: day, hours: slots[slot].$1, minutes: slots[slot].$2));
          if (at.isBefore(now.add(const Duration(hours: 2)))) continue;
          if (day == 0 && slot == 0 && ctx.proverbsDoneToday) continue;
          if (id >= _base + 32) break;
          final m = message(dialect, slot, at.difference(epoch).inDays, ctx);
          await _plugin.zonedSchedule(
            id: id++,
            title: m.$1,
            body: m.$2,
            scheduledDate: at,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
      final gift = ctx.nextGiftAt;
      if (gift != null && gift.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
        final m = giftMessage(dialect);
        await _plugin.zonedSchedule(
          id: _giftId,
          title: m.$1,
          body: m.$2,
          scheduledDate: tz.TZDateTime.from(gift, tz.local),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Reminder scheduling failed: $e');
    }
  }

  /// Shows one reminder right away, so the player can see that notifications reach them.
  Future<bool> sendTest(Dialect dialect, ReminderContext ctx) async {
    await init();
    if (!_ready) return false;
    try {
      final m = message(dialect, 2, DateTime.now().day, ctx);
      await _plugin.show(id: _base + 40, title: m.$1, body: m.$2, notificationDetails: _details(dialect));
      return true;
    } catch (e) {
      debugPrint('Test reminder failed: $e');
      return false;
    }
  }

  static const _giftId = _base + 50;

  /// Morning, midday and evening, local time.
  static const slots = [(10, 0), (14, 0), (19, 30)];

  NotificationDetails _details(Dialect d) => NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_reminder',
      d == Dialect.sorani ? 'بیرخستنەوەی ڕۆژانە' : 'Bîranîna rojane',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  static (String, String) giftMessage(Dialect d) => d == Dialect.sorani
      ? ('دیارییەکەت ئامادەیە', 'سندوقە نهێنییەکەت ئامادەیە، وەرە و بیکەرەوە.')
      : ('Diyariya te amade ye', 'Sindoqa te ya veşartî amade ye, were û veke.');

  /// The text for [slot] (0 morning, 1 midday, 2 evening) on day number [day].
  static (String, String) message(Dialect d, int slot, int day, ReminderContext c) {
    final so = d == Dialect.sorani;
    switch (slot) {
      case 0:
        return switch (day % 3) {
          0 =>
            so
                ? ('پەندەکانی ئەمڕۆ ئامادەن', 'دوو پەندی پێشینانی نوێ چاوەڕێتن. دەتوانیت بیاندۆزیتەوە؟')
                : ('Gotinên îro amade ne', 'Du gotinên pêşiyan ên nû li benda te ne. Tu dikarî wan bibînî?'),
          1 =>
            so
                ? ('بەیانیت باش!', 'پەندێکی کوردی لەگەڵ چای بەیانی؟ پەندەکانی ئەمڕۆ چاوەڕێتن.')
                : ('Rojbaş!', 'Bi çaya sibehê re gotineke pêşiyan? Gotinên îro li benda te ne.'),
          _ =>
            so
                ? ('گوڵچنی ئەمڕۆ', 'شیعرێکی جوان و وتەیەکی ناوازە بۆت هەڵبژێردراوە.')
                : ('Gulçina îro', 'Helbesteke xweş û gotineke bijare ji bo te hatine hilbijartin.'),
        };
      case 1:
        if (day % 3 == 2) {
          final t = c.pisheTitles.isEmpty ? null : c.pisheTitles[(day ~/ 3) % c.pisheTitles.length];
          return so
              ? ('پیشە: جیهانی کار', t == null ? 'پیشەیەکی نوێ بدۆزەرەوە کە کەس پێی نەگوتوویت. هەزاران پیشە چاوەڕێتن.' : 'دەزانیت «$t» چییە؟ لە بەشی پیشە بیخوێنەوە و ڕێگای فێربوونی ببینە.')
              : ('Pîşe: cîhana kar', t == null ? 'Pîşeyeke nû bibîne ku kesî ji te re negotiye. Bi hezaran pîşe li benda te ne.' : 'Tu dizanî «$t» çi ye? Di beşa Pîşe de bixwîne û rêya fêrbûnê bibîne.');
        }
        if (day % 3 == 0) {
          final t = c.nextLesson;
          return so
              ? ('کاتی فێربوونە', t == null ? 'پێنج خولەک بەسە: وانەیەکی نوێی کوردی چاوەڕێتە.' : 'پێنج خولەک بەسە: وانەی «$t» چاوەڕێتە.')
              : ('Dema fêrbûnê ye', t == null ? 'Pênc deqe bes e: waneyeke nû ya kurdî li benda te ye.' : 'Pênc deqe bes e: waneya «$t» li benda te ye.');
        }
        return so
            ? ('پێشبڕکێ', 'پرسیارێکی نوێی پێشبڕکێ چاوەڕێتە. زانیاریت تاقی بکەرەوە!')
            : ('Pêşbazî', 'Pirseke nû ya pêşbaziyê li benda te ye. Zanîna xwe biceribîne!');
      default:
        final place = c.placeName;
        final left = c.levelsLeft;
        if (place != null && left != null && left > 0 && day % 3 != 2) {
          return so ? (place, 'تەنیا $left ئاست ماوە بۆ تەواوکردنی $place!') : (place, 'Tenê $left ast mane heta ku tu $place biqedînî!');
        }
        return day.isEven
            ? (so ? ('ئاستی داهاتوو', 'پیتەکان چاوەڕێی تۆن! با گەشتەکەت بەردەوام بێت.') : ('Asta din', 'Tîp li benda te ne! Bila rêwîtiya te bidome.'))
            : (so ? ('ڕیزی ڕۆژانەت مەشکێنە', 'ئەمڕۆش وەرە و ڕیزەکەت درێژتر بکە.') : ('Zincîra rojan neşikîne', 'Îro jî were û zincîra xwe dirêjtir bike.'));
    }
  }
}

/// What the reminders can mention: the current place, the next lesson, the next gift box.
class ReminderContext {
  const ReminderContext({this.placeName, this.levelsLeft, this.nextLesson, this.nextGiftAt, this.proverbsDoneToday = false, this.pisheTitles = const []});
  final String? placeName;
  final int? levelsLeft;
  final String? nextLesson;
  final DateTime? nextGiftAt;
  final bool proverbsDoneToday;

  /// Kurdish names of a few careers worth knowing, for the Pîşe reminder.
  final List<String> pisheTitles;
}
