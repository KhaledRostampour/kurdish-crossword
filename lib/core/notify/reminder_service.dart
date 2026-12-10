import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/dialect.dart';

/// Daily "come back" reminders as local notifications: one a day at [hour]:00 for the next
/// [days] days, each with a different invitation (proverb, lesson, poem, challenge, game).
/// Re-armed on every launch and when the app goes to the background, so the first one is
/// always tomorrow once the player has played today. Nothing leaves the phone.
class ReminderService {
  static const hour = 19;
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

  Future<void> reschedule({required bool enabled, required Dialect dialect, required bool playedToday}) async {
    await init();
    if (!_ready) return;
    try {
      for (var i = 0; i < days + 1; i++) {
        await _plugin.cancel(id: _base + i);
      }
      if (!enabled) return;
      final now = tz.TZDateTime.now(tz.local);
      final msgs = _messages(dialect);
      var first = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
      if (playedToday || !first.isAfter(now)) first = first.add(const Duration(days: 1));
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          dialect == Dialect.sorani ? 'بیرخستنەوەی ڕۆژانە' : 'Bîranîna rojane',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      );
      for (var i = 0; i < days; i++) {
        final at = first.add(Duration(days: i));
        final m = msgs[(at.difference(tz.TZDateTime(tz.local, 2026)).inDays) % msgs.length];
        await _plugin.zonedSchedule(
          id: _base + i,
          title: m.$1,
          body: m.$2,
          scheduledDate: at,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Reminder scheduling failed: $e');
    }
  }

  static List<(String, String)> _messages(Dialect d) => d == Dialect.sorani
      ? const [
          ('پەندی ئەمڕۆ ئامادەیە', 'دوو پەندی نوێ چاوەڕێتن. دەتوانیت بیاندۆزیتەوە؟'),
          ('وانەیەکی کوردی', 'تەنیا پێنج خولەک: وانەیەکی نوێ لە فێربوونی کوردی.'),
          ('گوڵچنی ئەمڕۆ', 'شیعرێکی جوان و وتەیەکی ناوازە بۆت هەڵبژێردراوە.'),
          ('ئاستی داهاتوو', 'پیتەکان چاوەڕێی تۆن! با گەشتەکەت بەردەوام بێت.'),
          ('تەحەدای ئەمڕۆ', 'زانیاریت دەربارەی کوردستان تاقی بکەرەوە.'),
          ('ڕیزی ڕۆژانەت مەشکێنە', 'ئەمڕۆش وەرە و ڕیزەکەت درێژتر بکە.'),
        ]
      : const [
          ('Gotina îro amade ye', 'Du gotinên pêşiyan ên nû li benda te ne. Tu dikarî wan bibînî?'),
          ('Waneyeke kurdî', 'Tenê pênc deqe: waneyeke nû ya fêrbûna kurdî.'),
          ('Gulçina îro', 'Helbesteke xweş û gotineke bijare ji bo te hatine hilbijartin.'),
          ('Asta din', 'Tîp li benda te ne! Bila rêwîtiya te bidome.'),
          ('Pêşbirka îro', 'Zanîna xwe ya li ser Kurdistanê biceribîne.'),
          ('Zincîra rojan neşikîne', 'Îro jî were û zincîra xwe dirêjtir bike.'),
        ];
}
