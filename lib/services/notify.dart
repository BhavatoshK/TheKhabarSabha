import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../config.dart';
import '../models.dart';
import 'api.dart';

/// Breaking news notifications – bina Firebase/OneSignal ke.
/// Phone har ~15 minute me website se राष्ट्रीय / विशेष पड़ताल ki nayi khabar
/// check karta hai aur nayi ho to notification dikhata hai.
class NotifyService {
  static const _task = 'tks_breaking_check';
  static const _channelId = 'tks_breaking';
  static final _plugin = FlutterLocalNotificationsPlugin();

  /// Notification par tap -> is post ID ko kholna hai
  static final ValueNotifier<int?> tappedPostId = ValueNotifier<int?>(null);

  static Future<void> init() async {
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (r) {
        final id = int.tryParse(r.payload ?? '');
        if (id != null) tappedPostId.value = id;
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      final id = int.tryParse(launch?.notificationResponse?.payload ?? '');
      if (id != null) tappedPostId.value = id;
    }
    await Workmanager().initialize(callbackDispatcher);
  }

  /// Toggle ON/OFF
  static Future<bool> setEnabled(bool on) async {
    if (on) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission() ?? true;
      if (!granted) return false;
      await _rememberLatest(); // purani khabron ka alert na aaye
      await Workmanager().registerPeriodicTask(
        _task,
        _task,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
      return true;
    } else {
      await Workmanager().cancelByUniqueName(_task);
      return false;
    }
  }

  static Future<void> _rememberLatest() async {
    try {
      final ids = await Api.instance.idsFor(AppConfig.breakingSlugs);
      final items = await Api.instance.latestLight(ids, perPage: 1);
      if (items.isNotEmpty) {
        final p = await SharedPreferences.getInstance();
        await p.setInt('notif_last_id', items.first['id'] as int);
      }
    } catch (_) {}
  }

  /// Background me chalne wala check
  static Future<void> check() async {
    final p = await SharedPreferences.getInstance();
    if (!(p.getBool('notif') ?? true)) return;
    final hour = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30)).hour;
    final quiet = AppConfig.quietFrom > AppConfig.quietTo
        ? (hour >= AppConfig.quietFrom || hour < AppConfig.quietTo)
        : (hour >= AppConfig.quietFrom && hour < AppConfig.quietTo);

    final ids = await Api.instance.idsFor(AppConfig.breakingSlugs);
    final items = await Api.instance.latestLight(ids, perPage: 5);
    if (items.isEmpty) return;
    final lastId = p.getInt('notif_last_id');
    final newestId = items.first['id'] as int;
    if (lastId == null) {
      await p.setInt('notif_last_id', newestId);
      return;
    }
    final fresh = items
        .where((e) => (e['id'] as int) > lastId)
        .where((e) {
          final d = DateTime.tryParse('${e['date']}');
          return d == null ||
              DateTime.now().difference(d) < const Duration(hours: 6);
        })
        .toList();
    await p.setInt('notif_last_id', newestId);
    if (fresh.isEmpty || quiet) return;

    // ek baar me zyada se zyada 2 alert – spam nahi
    for (final e in fresh.take(2)) {
      final title = decodeHtml(_rendered(e['title']));
      final body = stripHtml(_rendered(e['excerpt']));
      await _plugin.show(
        e['id'] as int,
        title,
        body.isEmpty ? 'पूरी खबर पढ़ने के लिए टैप करें' : body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'ब्रेकिंग न्यूज़',
            channelDescription: 'The Khabar Sabha की बड़ी खबरें',
            importance: Importance.high,
            priority: Priority.high,
            color: AppConfig.red,
            styleInformation: BigTextStyleInformation(body),
            groupKey: 'tks_news',
          ),
        ),
        payload: '${e['id']}',
      );
    }
  }

  static String _rendered(dynamic v) =>
      v is Map ? '${v['rendered'] ?? ''}' : '${v ?? ''}';
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, input) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await NotifyService.check();
    } catch (_) {}
    return true;
  });
}
