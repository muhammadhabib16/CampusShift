import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/item_model.dart';

/// 5 modul fungsional CampuShift (PRD Bagian 2.1 & 2.9).
enum NotificationModule {
  /// Modul 1: Listing Barang & Kondisi Fisik (N-01 Listing Stale Alert).
  listing,

  /// Modul 2: Safe-Meet & Pertemuan (N-02 Meeting Reminder & status pertemuan).
  safeMeet,

  /// Modul 3: Barter & Negosiasi (N-03 Barter Alert).
  barter,

  /// Modul 4: Serah Terima QR & Reputasi (N-04 Handover Success, N-05 Review Reminder).
  handover,

  /// Modul 5: Hibah Sosial (N-06 Claim Status Alert, N-07 Pickup Reminder).
  socialGrant,
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static const String customSoundResource = 'campusshift_notif';
  static const String customIosSoundFile = 'campusshift_notif.wav';
  static const RawResourceAndroidNotificationSound customAndroidSound =
      RawResourceAndroidNotificationSound(customSoundResource);

  static const AndroidNotificationChannel listingChannel =
      AndroidNotificationChannel(
        'campusshift_m1_listing_v2',
        'Modul 1 · Listing Barang',
        description: 'Notifikasi barang yang lama belum terjual (N-01)',
        importance: Importance.high,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static const AndroidNotificationChannel safeMeetChannel =
      AndroidNotificationChannel(
        'campusshift_m2_safemeet_v2',
        'Modul 2 · Safe-Meet & Pertemuan',
        description: 'Notifikasi ajakan, konfirmasi, dan pengingat pertemuan (N-02)',
        importance: Importance.max,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static const AndroidNotificationChannel barterChannel =
      AndroidNotificationChannel(
        'campusshift_m3_barter_v2',
        'Modul 3 · Barter & Negosiasi',
        description: 'Notifikasi tawaran barter, tawaran balik, dan kesepakatan (N-03)',
        importance: Importance.max,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static const AndroidNotificationChannel handoverChannel =
      AndroidNotificationChannel(
        'campusshift_m4_handover_v2',
        'Modul 4 · Serah Terima QR & Reputasi',
        description: 'Notifikasi serah terima berhasil dan pengingat ulasan (N-04, N-05)',
        importance: Importance.max,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static const AndroidNotificationChannel socialGrantChannel =
      AndroidNotificationChannel(
        'campusshift_m5_hibah_v2',
        'Modul 5 · Hibah Sosial',
        description: 'Notifikasi status klaim hibah dan pengingat pengambilan (N-06, N-07)',
        importance: Importance.max,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static const List<AndroidNotificationChannel> allModuleChannels = [
    listingChannel,
    safeMeetChannel,
    barterChannel,
    handoverChannel,
    socialGrantChannel,
  ];

  static AndroidNotificationChannel channelFor(NotificationModule module) {
    switch (module) {
      case NotificationModule.listing:
        return listingChannel;
      case NotificationModule.safeMeet:
        return safeMeetChannel;
      case NotificationModule.barter:
        return barterChannel;
      case NotificationModule.handover:
        return handoverChannel;
      case NotificationModule.socialGrant:
        return socialGrantChannel;
    }
  }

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
      // Hapus channel lama tanpa custom sound agar pengaturan notifikasi rapi.
      for (final legacyId in const [
        'campusshift_activity_alerts',
        'stale_alert_channel',
        'handover_channel',
      ]) {
        await androidPlugin?.deleteNotificationChannel(channelId: legacyId);
      }
      for (final channel in allModuleChannels) {
        await androidPlugin?.createNotificationChannel(channel);
      }
      await androidPlugin?.requestNotificationsPermission();

      _initialized = true;
    } catch (_) {}
  }

  static Future<void> showPopup({
    required int id,
    required String title,
    required String body,
    String? payload,
    NotificationModule module = NotificationModule.safeMeet,
  }) async {
    if (kIsWeb) return;
    try {
      if (!_initialized) await init();

      final channel = channelFor(module);
      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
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
            listingChannel.id,
            listingChannel.name,
            channelDescription: listingChannel.description,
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
