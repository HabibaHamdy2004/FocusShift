import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/app_models.dart';

/// Bridge to native Android services (notifications, app blocking, notification batching).
/// Falls back gracefully on platforms where native Android services are unavailable.
class PlatformBridge {
  PlatformBridge._();

  static const MethodChannel _channel = MethodChannel('com.example.focusshift/native');

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<Map<String, bool>> getPermissionStatus() async {
    if (!isAndroid) {
      return {
        'notifications': true,
        'usageStats': false,
        'overlay': false,
        'notificationListener': false,
      };
    }
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('getPermissionStatus');
      return {
        'notifications': result?['notifications'] == true,
        'usageStats': result?['usageStats'] == true,
        'overlay': result?['overlay'] == true,
        'notificationListener': result?['notificationListener'] == true,
      };
    } catch (_) {
      return {
        'notifications': false,
        'usageStats': false,
        'overlay': false,
        'notificationListener': false,
      };
    }
  }

  static Future<void> openPermissionSettings(String type) async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod('openPermissionSettings', {'type': type});
    } catch (_) {}
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String channelId = 'focusshift_general',
    bool isPrivate = false,
  }) async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod('showNotification', {
        'id': id,
        'title': title,
        'body': isPrivate ? 'New private message in FocusShift.' : body,
        'channelId': channelId,
        'isPrivate': isPrivate,
      });
    } catch (_) {}
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime triggerAt,
    String channelId = 'focusshift_reminders',
    bool isPrivate = false,
  }) async {
    if (!isAndroid) return;
    if (triggerAt.isBefore(DateTime.now())) return;
    try {
      await _channel.invokeMethod('scheduleNotification', {
        'id': id,
        'title': title,
        'body': isPrivate ? 'New private message in FocusShift.' : body,
        'triggerAtMs': triggerAt.millisecondsSinceEpoch,
        'channelId': channelId,
        'isPrivate': isPrivate,
      });
    } catch (_) {}
  }

  static Future<void> cancelNotification(int id) async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod('cancelNotification', {'id': id});
    } catch (_) {}
  }

  static Future<bool> startFocusBlocking({
    required List<String> blockedApps,
    required List<String> blockedWebsites,
    required bool muteNotifications,
    required int endAtMs,
    required String ifThenPlan,
  }) async {
    if (!isAndroid) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('startFocusBlocking', {
        'blockedApps': blockedApps,
        'blockedWebsites': blockedWebsites,
        'muteNotifications': muteNotifications,
        'endAtMs': endAtMs,
        'ifThenPlan': ifThenPlan,
      });
      return ok == true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> stopFocusBlocking() async {
    if (!isAndroid) return;
    try {
      await _channel.invokeMethod('stopFocusBlocking');
    } catch (_) {}
  }

  static Future<List<MutedNotificationItem>> consumeBatchedNotifications() async {
    if (!isAndroid) return const [];
    try {
      final raw = await _channel.invokeListMethod<dynamic>('consumeBatchedNotifications');
      if (raw == null) return const [];
      return raw.whereType<Map>().map((m) {
        return MutedNotificationItem(
          appName: m['appName']?.toString() ?? '',
          title: m['title']?.toString() ?? '',
          text: m['text']?.toString() ?? '',
          timestampMs: (m['timestampMs'] as num?)?.toInt() ?? 0,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }
}
