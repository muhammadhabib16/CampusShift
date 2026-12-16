import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/item_model.dart';

enum NotificationModule {
  listing,
  safeMeet,
  barter,
  handover,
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

  static const InitializationSettings defaultInitSettings =
      InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      );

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
        description:
            'Notifikasi ajakan, konfirmasi, dan pengingat pertemuan (N-02)',
        importance: Importance.max,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static const AndroidNotificationChannel barterChannel =
      AndroidNotificationChannel(
        'campusshift_m3_barter_v2',
        'Modul 3 · Barter & Negosiasi',
        description:
            'Notifikasi tawaran barter, tawaran balik, dan kesepakatan (N-03)',
        importance: Importance.max,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static const AndroidNotificationChannel handoverChannel =
      AndroidNotificationChannel(
        'campusshift_m4_handover_v2',
        'Modul 4 · Serah Terima QR & Reputasi',
        description:
            'Notifikasi serah terima berhasil dan pengingat ulasan (N-04, N-05)',
        importance: Importance.max,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
      );

  static const AndroidNotificationChannel socialGrantChannel =
      AndroidNotificationChannel(
        'campusshift_m5_hibah_v2',
        'Modul 5 · Hibah Sosial',
        description:
            'Notifikasi status klaim hibah dan pengingat pengambilan (N-06, N-07)',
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

  static const List<String> _legacyChannelIds = [
    'campusshift_activity_alerts',
    'stale_alert_channel',
    'handover_channel',
  ];

  static AndroidNotificationChannel channelFor(NotificationModule module) {
    return switch (module) {
      NotificationModule.listing => listingChannel,
      NotificationModule.safeMeet => safeMeetChannel,
      NotificationModule.barter => barterChannel,
      NotificationModule.handover => handoverChannel,
      NotificationModule.socialGrant => socialGrantChannel,
    };
  }

  static NotificationDetails buildNotificationDetails({
    required AndroidNotificationChannel channel,
    required String body,
    String? ticker,
    Importance importance = Importance.max,
    Priority priority = Priority.max,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: importance,
        priority: priority,
        playSound: true,
        sound: customAndroidSound,
        enableVibration: true,
        ticker: ticker,
        icon: '@mipmap/ic_launcher',
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: customIosSoundFile,
      ),
    );
  }

  static Future<void> init() async {
    if (kIsWeb || _initialized) return;

    try {
      await _notificationsPlugin.initialize(settings: defaultInitSettings);

      final androidPlugin = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      for (final legacyId in _legacyChannelIds) {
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
      await _notificationsPlugin.show(
        id: id & 0x7fffffff,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: buildNotificationDetails(
          channel: channel,
          body: body,
          ticker: title,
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

      for (final item in stale) {
        final key =
            'stale_alert_${item.id}_${item.lastListingUpdateAt!.millisecondsSinceEpoch}';
        if (prefs.getBool(key) == true) continue;

        final days = DateTime.now().difference(item.lastListingUpdateAt!).inDays;
        final body =
            'Barang "${item.title}" sudah $days hari belum ada peminat. Coba sesuaikan harga atau perbarui deskripsi.';
        await _notificationsPlugin.show(
          id: 50000 + (int.tryParse(item.id) ?? item.id.hashCode) % 10000,
          title: 'Listing Belum Laku 💡',
          body: body,
          notificationDetails: buildNotificationDetails(
            channel: listingChannel,
            body: body,
            importance: Importance.high,
            priority: Priority.high,
          ),
        );
        await prefs.setBool(key, true);
      }
    } catch (_) {}
  }
}
