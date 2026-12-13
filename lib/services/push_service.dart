import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'backend.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class PushService {
  PushService._();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'campusshift_push',
    'Aktivitas Transaksi',
    description: 'Ajakan pertemuan, tawaran barter, dan status klaim hibah',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static bool _ready = false;
  static StreamSubscription<String>? _refreshSub;

  static void Function(Map<String, dynamic> data)? onTap;

  static Future<void> init() async {
    if (kIsWeb || _ready) return;
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

      const initSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      );
      await _local.initialize(settings: initSettings);

      final androidPlugin = _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(_channel);
      await androidPlugin?.requestNotificationsPermission();

      FirebaseMessaging.onMessage.listen(_showForeground);

      FirebaseMessaging.onMessageOpenedApp.listen((m) => onTap?.call(m.data));
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) {
        Future.microtask(() => onTap?.call(initial.data));
      }

      _ready = true;
    } catch (e) {
      debugPrint('PushService.init gagal: $e');
    }
  }

  static Future<void> registerDevice() async {
    if (!_ready) return;
    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _sendToken(token);

      _refreshSub ??= FirebaseMessaging.instance.onTokenRefresh.listen(
        _sendToken,
      );
    } catch (e) {
      debugPrint('PushService.registerDevice gagal: $e');
    }
  }

  static Future<void> unregisterDevice() async {
    if (!_ready) return;
    try {
      await _refreshSub?.cancel();
      _refreshSub = null;
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && await Backend.isOnline()) {
        await Backend.client.delete(
          '/users/me/fcm-token',
          body: {'token': token},
        );
      }
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('PushService.unregisterDevice gagal: $e');
    }
  }

  static Future<void> _sendToken(String token) async {
    if (!await Backend.isOnline()) return;
    try {
      await Backend.client.post(
        '/users/me/fcm-token',
        body: {'token': token, 'platform': 'android'},
      );
    } catch (e) {
      debugPrint('PushService: gagal mengirim token: $e');
    }
  }

  static Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _local.show(
      id:
          (message.messageId ?? '${DateTime.now().microsecondsSinceEpoch}')
              .hashCode &
          0x7fffffff,
      title: notification.title,
      body: notification.body,
      payload: jsonEncode(message.data),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          enableVibration: true,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(notification.body ?? ''),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }
}
