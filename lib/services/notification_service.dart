import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/item_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static const String customSoundResource = 'notification_sound';
  static const String customIosSoundFile = 'notification_sound.wav';
  static const RawResourceAndroidNotificationSound customAndroidSound =
      RawResourceAndroidNotificationSound(customSoundResource);

  static const AndroidNotificationChannel _activityChannel =
      AndroidNotificationChannel(
        'campusshift_activity_alerts_v2',
        'Notifikasi Aktivitas CampuShift',
        description:
            'Pop-up untuk ajakan pertemuan, tawaran barter, klaim hibah, dan serah terima',
        importance: Importance.max,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static const AndroidNotificationChannel _staleChannel =
      AndroidNotificationChannel(
        'stale_alert_channel_v2',
        'Stale Listing Alerts',
        description: 'Notifikasi untuk barang yang lama belum terjual',
        importance: Importance.high,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static Future<void> init() async {
    if (kIsWeb || _initialized) return;

    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(settings: initSettings);

      final androidPlugin = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.deleteNotificationChannel(
        channelId: 'campusshift_activity_alerts',
      );
      await androidPlugin?.deleteNotificationChannel(
        channelId: 'stale_alert_channel',
      );
      await androidPlugin?.createNotificationChannel(_activityChannel);
      await androidPlugin?.createNotificationChannel(_staleChannel);
      await androidPlugin?.requestNotificationsPermission();

      _initialized = true;
    } catch (_) {}
  }

  static Future<void> showPopup({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) return;
    try {
      if (!_initialized) await init();

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            _activityChannel.id,
            _activityChannel.name,
            channelDescription: _activityChannel.description,
            importance: Importance.max,
            priority: Priority.max,
            playSound: true,
            sound: customAndroidSound,
            enableVibration: true,
            ticker: title,
            icon: '@mipmap/ic_launcher',
            styleInformation: BigTextStyleInformation(body),
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: customIosSoundFile,
      );

      await _notificationsPlugin.show(
        id: id & 0x7fffffff,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        ),
      );
    } catch (_) {}
  }

  static const Duration staleAfter = Duration(days: 14);

  static List<ItemModel> staleListings(List<ItemModel> items, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    return items
        .where(
          (i) =>
              i.status == 'Available' &&
              i.lastListingUpdateAt != null &&
              reference.difference(i.lastListingUpdateAt!) >= staleAfter,
        )
        .toList();
  }

  static Future<void> checkStaleListings(List<ItemModel> items) async {
    if (kIsWeb) return;
    final stale = staleListings(items);
    if (stale.isEmpty) return;

    try {
      if (!_initialized) await init();
      final prefs = await SharedPreferences.getInstance();
      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            _staleChannel.id,
            _staleChannel.name,
            channelDescription: _staleChannel.description,
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            sound: customAndroidSound,
            icon: '@mipmap/ic_launcher',
          );
      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: customIosSoundFile,
      );
      final NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      for (final item in stale) {
        final key =
            'stale_alert_${item.id}_${item.lastListingUpdateAt!.millisecondsSinceEpoch}';
        if (prefs.getBool(key) == true) continue;

        final days = DateTime.now().difference(item.lastListingUpdateAt!).inDays;
        await _notificationsPlugin.show(
          id: 50000 + (int.tryParse(item.id) ?? item.id.hashCode) % 10000,
          title: 'Listing Belum Laku 💡',
          body:
              'Barang "${item.title}" sudah $days hari belum ada peminat. Coba sesuaikan harga atau perbarui deskripsi.',
          notificationDetails: platformDetails,
        );
        await prefs.setBool(key, true);
      }
    } catch (_) {}
  }
}
