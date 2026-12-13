import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import '../config.dart';
import '../screens/article_screen.dart';
import 'api.dart';

/// Breaking news push notifications (OneSignal – free plan)
class PushService {
  static bool get enabled => AppConfig.oneSignalAppId.isNotEmpty;

  static Future<void> init(GlobalKey<NavigatorState> nav, bool optedIn) async {
    if (!enabled) return;
    OneSignal.initialize(AppConfig.oneSignalAppId);
    OneSignal.Notifications.addClickListener((event) async {
      final data = event.notification.additionalData ?? {};
      final rawId = data['post_id'];
      final id = rawId is int ? rawId : int.tryParse('$rawId');
      final ctx = nav.currentContext;
      if (id == null || ctx == null) return;
      try {
        final post = await Api.instance.post(id);
        nav.currentState?.push(MaterialPageRoute(
            builder: (_) => ArticleScreen(post: post)));
      } catch (_) {}
    });
    if (optedIn) {
      await OneSignal.Notifications.requestPermission(true);
      OneSignal.User.pushSubscription.optIn();
    } else {
      OneSignal.User.pushSubscription.optOut();
    }
  }

  static Future<void> setOptIn(bool v) async {
    if (!enabled) return;
    if (v) {
      await OneSignal.Notifications.requestPermission(true);
      OneSignal.User.pushSubscription.optIn();
    } else {
      OneSignal.User.pushSubscription.optOut();
    }
  }
}
