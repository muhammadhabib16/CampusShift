import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'backend.dart';
import 'notification_service.dart';

const AndroidNotificationChannel _pushChannel = AndroidNotificationChannel(
  'campusshift_push_v2',
  'Aktivitas Transaksi',
  description: 'Ajakan pertemuan, tawaran barter, dan status klaim hibah',
  importance: Importance.max,
  playSound: true,
  sound: NotificationService.customAndroidSound,
  enableVibration: true,
);

AndroidNotificationChannel _channelForPayload(Map<String, dynamic> data) {
  switch ('${data['type'] ?? ''}'.toLowerCase()) {
    case 'listing':
      return NotificationService.listingChannel;
    case 'meetup':
      return '${data['status'] ?? ''}' == 'Selesai'
          ? NotificationService.handoverChannel
          : NotificationService.safeMeetChannel;
    case 'barter':
      return NotificationService.barterChannel;
    case 'handover':
    case 'review':
      return NotificationService.handoverChannel;
    case 'claim':
    case 'grant':
      return NotificationService.socialGrantChannel;
    default:
      return _pushChannel;
  }
}

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  if (message.notification != null) return;

  final title = '${message.data['title'] ?? ''}'.trim();
  final body = '${message.data['body'] ?? ''}'.trim();
  if (title.isEmpty && body.isEmpty) return;

  final plugin = FlutterLocalNotificationsPlugin();
  const initSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );
  await plugin.initialize(settings: initSettings);
  final channel = _channelForPayload(message.data);
  await plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  await plugin.show(
    id:
        (message.messageId ?? '${DateTime.now().microsecondsSinceEpoch}')
            .hashCode &
        0x7fffffff,
    title: title.isEmpty ? 'CampuShift' : title,
    body: body,
    payload: jsonEncode(message.data),
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        sound: NotificationService.customAndroidSound,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: NotificationService.customIosSoundFile,
      ),
    ),
  );
}

class PushService {
  PushService._();

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static bool _ready = false;
  static StreamSubscription<String>? _refreshSub;

  static void Function(Map<String, dynamic> data)? onTap;
  static VoidCallback? onForegroundMessage;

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
      await _local.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload == null || payload.isEmpty) return;
          try {
            final decoded = jsonDecode(payload);
            if (decoded is Map) {
              onTap?.call(Map<String, dynamic>.from(decoded));
            }
          } catch (_) {}
        },
      );

      final androidPlugin = _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.deleteNotificationChannel(
        channelId: 'campusshift_push',
      );
      await androidPlugin?.createNotificationChannel(_pushChannel);
      for (final channel in NotificationService.allModuleChannels) {
        await androidPlugin?.createNotificationChannel(channel);
      }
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
    onForegroundMessage?.call();
    final title = (message.notification?.title ?? '${message.data['title'] ?? ''}')
        .trim();
    final body = (message.notification?.body ?? '${message.data['body'] ?? ''}')
        .trim();
    if (title.isEmpty && body.isEmpty) return;

    final channel = _channelForPayload(message.data);
    await _local.show(
      id:
          (message.messageId ?? '${DateTime.now().microsecondsSinceEpoch}')
              .hashCode &
          0x7fffffff,
      title: title.isEmpty ? 'CampuShift' : title,
      body: body,
      payload: jsonEncode(message.data),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          sound: NotificationService.customAndroidSound,
          enableVibration: true,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: NotificationService.customIosSoundFile,
        ),
      ),
    );
  }
}
