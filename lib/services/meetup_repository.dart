import 'package:flutter/foundation.dart';

import '../models/meetup.dart';
import '../models/safe_meet_point.dart';
import '../utils/haversine.dart';
import 'backend.dart';
import '../utils/error_message.dart';

class MeetupRepository extends ChangeNotifier {
  static final MeetupRepository _instance = MeetupRepository._internal();
  factory MeetupRepository() => _instance;
  MeetupRepository._internal();

  static int currentUserId = 1;
  static String currentUserName = 'Bayu Mutawakkil';
  static String currentUserNim = '2411522023';

  static bool _loggedIn = false;

  static void setCurrentUser({
    required int id,
    required String name,
    required String nim,
  }) {
    final changedUser = _loggedIn && currentUserId != id;
    currentUserId = id;
    currentUserName = name;
    currentUserNim = nim;
    _loggedIn = true;
    final repo = MeetupRepository();
    if (changedUser || !repo._onlineMode) {
      repo._meetups.clear();
      repo._initialized = true;
    }
  }

  final List<SafeMeetPoint> _officialPoints = [
    SafeMeetPoint(
      id: 1,
      name: 'Pos Satpam Gerbang Utama Kampus',
      category: 'Pos Satpam',
      latitude: -0.91352,
      longitude: 100.45805,
      description: 'Pos penjagaan gerbang utama. Berada tepat di samping pos satpam yang dijaga 24 jam dengan penerangan maksimal.',
      type: 'Official',
      operationalHours: '24 Jam (Setiap Hari)',
      landmark: 'Samping Portal Utama Masuk Kampus',
      safetyFeatures: [
        'Petugas Satpam Siaga 24 Jam',
        'Area Terbuka & Ramai Lalu Lintas Kampus',
        'Penerangan Terang Benderang',
        'Kamera CCTV Pantauan Gerbang',
      ],
    ),
    SafeMeetPoint(
      id: 2,
      name: 'Perpustakaan Pusat Kampus (Lantai 1)',
      category: 'Perpustakaan',
      latitude: -0.91480,
      longitude: 100.46120,
      description: 'Lobby utama lantai 1 Perpustakaan Pusat dekat pintu putar masuk & meja resepsionis.',
      type: 'Official',
      operationalHours: '08.00 - 18.00 WIB (Senin - Jumat)',
      landmark: 'Lobby Utama Lantai 1 dekat Meja Resepsionis',
      safetyFeatures: [
        'CCTV 24 Jam Terkoneksi Pusat Monitoring',
        'Staf Perpustakaan & Petugas Jaga Aktif',
        'Koneksi Wi-Fi Kampus Cepat',
        'Fasilitas Kursi Tunggu & Colokan Listrik',
      ],
    ),
    SafeMeetPoint(
      id: 3,
      name: 'Gedung Rektorat & Pusat Pelayanan Mahasiswa',
      category: 'Gedung Pusat',
      latitude: -0.91550,
      longitude: 100.45950,
      description: 'Selasar sayap timur Gedung Rektorat, tepat di depan kantor BAAK dan ATM Center.',
      type: 'Official',
      operationalHours: '07.30 - 17.00 WIB (Senin - Sabtu)',
      landmark: 'Depan Galeri ATM Center & BAAK',
      safetyFeatures: [
        'Pos Satpam Gedung Rektorat',
        'Dekat ATM Center Ber-CCTV',
        'Area Terbuka Ramai Mahasiswa & Dosen',
      ],
    ),
    SafeMeetPoint(
      id: 4,
      name: 'Selasar Fakultas Teknik (Dekat Pos Satpam FT)',
      category: 'Selasar',
      latitude: -0.91200,
      longitude: 100.46250,
      description: 'Gazebo & selasar terbuka lantai 1 Fakultas Teknik dekat pos keamanan fakultas.',
      type: 'Official',
      operationalHours: '07.00 - 21.00 WIB',
      landmark: 'Gazebo Utama dekat Pos Satpam FT',
      safetyFeatures: [
        'Dekat Pos Satpam FT',
        'Area Luas & Mudah Dijangkau Kendaraan',
        'Penerangan Malam Hari Baik',
      ],
    ),
    SafeMeetPoint(
      id: 5,
      name: 'Pujasera & Kantin Sentral Mahasiswa',
      category: 'Area Ramai',
      latitude: -0.91600,
      longitude: 100.46300,
      description:
          'Area meja makan terbuka di dekat pintu masuk Pujasera Mahasiswa.',
      type: 'Official',
      operationalHours: '08.00 - 20.00 WIB',
      landmark: 'Pintu Masuk Pujasera Blok B',
      safetyFeatures: [
        'Area Publik Sangat Ramai',
        'Banyak Pedagang & Mahasiswa',
        'Mudah Memeriksa Kondisi Fisik Barang',
      ],
    ),
  ];

  final List<Meetup> _meetups = [];

  bool _initialized = false;
  bool _onlineMode = false;
  bool _isRefreshing = false;

  String? lastSyncError;

  bool get isOnlineMode => _onlineMode;
  bool get isRefreshing => _isRefreshing;

  void ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    if (_loggedIn) return;

    final now = DateTime.now();

    _meetups.add(
      Meetup(
        id: 101,
        itemId: 1,
        itemTitle: 'Buku Kalkulus Purcell Edisi 9',
        itemCategory: 'Buku Kuliah',
        itemPrice: 'Rp 85.000',
        itemType: 'Jual',
        requesterId: currentUserId,
        requesterName: currentUserName,
        requesterNim: currentUserNim,
        ownerId: 2,
        ownerName: 'Muhammad Racha',
        ownerNim: '2411522020',
        safeMeetPoint: _officialPoints[1],
        scheduledTime: now.add(const Duration(hours: 3)),
        notes:
            'Saya pakai jaket almamater biru, tunggu di dekat pintu masuk ya.',
        status: 'Dikonfirmasi',
        createdAt: now.subtract(const Duration(days: 1)),
        itemStatus: 'Reserved',
      ),
    );

    _meetups.add(
      Meetup(
        id: 102,
        itemId: 2,
        itemTitle: 'Laptop Stand Aluminium Adjustable',
        itemCategory: 'Elektronik / Alat Kuliah',
        itemPrice: 'Rp 120.000',
        itemType: 'Jual',
        requesterId: currentUserId,
        requesterName: currentUserName,
        requesterNim: currentUserNim,
        ownerId: 3,
        ownerName: 'Fadel Muhammad',
        ownerNim: '2411522029',
        safeMeetPoint: _officialPoints[0],
        scheduledTime: now.add(const Duration(days: 2, hours: 2)),
        notes: 'Mau cek engsel laptop stand-nya langsung di lokasi.',
        status: 'Diajukan',
        createdAt: now.subtract(const Duration(hours: 2)),
        itemStatus: 'Available',
      ),
    );

    _meetups.add(
      Meetup(
        id: 103,
        itemId: 99,
        itemTitle: 'Kamus Bahasa Inggris Oxford Advance',
        itemCategory: 'Buku & Referensi',
        itemPrice: 'Rp 65.000',
        itemType: 'Jual',
        requesterId: 4,
        requesterName: 'Ahmad Zaky',
        requesterNim: '2411522015',
        ownerId: currentUserId,
        ownerName: currentUserName,
        ownerNim: currentUserNim,
        safeMeetPoint: _officialPoints[2],
        scheduledTime: now.add(const Duration(hours: 5)),
        notes: 'Halo kak Bayu, saya mau ambil kamusnya sore ini.',
        status: 'Diajukan',
        createdAt: now.subtract(const Duration(hours: 1)),
        itemStatus: 'Available',
      ),
    );
  }

  Future<void> refresh() async {
    if (!await Backend.isOnline()) return;
    if (_isRefreshing) return;
    _isRefreshing = true;
    _onlineMode = true;
    _initialized = true;
    String? error;

    try {
      final points = Backend.list(
        await Backend.client.get('/safe-meet-points'),
      ).map(SafeMeetPoint.fromJson).toList();
      _serverPointIds = points.map((p) => p.id).toSet();
      if (points.isNotEmpty) {
        _officialPoints
          ..clear()
          ..addAll(points);
      } else {
        error = noServerPointsMessage;
      }
    } catch (e) {
      error = errorMessageOf(e, fallback: _connectionError);
    }

    try {
      final meetups = Backend.list(
        await Backend.client.get('/meetups/me'),
      ).map(Meetup.fromJson).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _meetups
        ..clear()
        ..addAll(meetups);
    } catch (e) {
      error ??= errorMessageOf(e, fallback: _connectionError);
    }

    lastSyncError = error;
    _isRefreshing = false;
    notifyListeners();
  }

  Set<int>? _serverPointIds;

  static const String noServerPointsMessage =
      'Daftar titik temu resmi belum tersedia. Coba lagi nanti atau hubungi '
      'admin CampuShift.';

  Future<void> _ensureServerPoint(SafeMeetPoint point) async {
    if (_serverPointIds == null) await refresh();
    final ids = _serverPointIds;
    if (ids == null) {
      throw ValidationException(lastSyncError ?? 'Gagal memuat titik temu dari server.');
    }
    if (ids.isEmpty) throw ValidationException(noServerPointsMessage);
    if (!ids.contains(point.id)) {
      throw ValidationException(
        'Titik temu "${point.name}" tidak terdaftar di server. Pilih ulang titik temu.',
      );
    }
  }

  static const String _connectionError =
      'Tidak dapat terhubung ke server. Periksa koneksi internet.';

  Future<Meetup> _remote(Future<dynamic> Function() call) async {
    try {
      final meetup = Meetup.fromJson(Backend.map(await call()));
      _upsert(meetup);
      return meetup;
    } catch (e) {
      throw ValidationException(errorMessageOf(e, fallback: _connectionError));
    }
  }

  void _upsert(Meetup meetup) {
    final index = _meetups.indexWhere((m) => m.id == meetup.id);
    if (index == -1) {
      _meetups.insert(0, meetup);
    } else {
      _meetups[index] = meetup;
    }
    notifyListeners();
  }

  List<SafeMeetPoint> getSafeMeetPoints({double? userLat, double? userLng}) {
    ensureInitialized();
    return HaversineHelper.processAndSortPoints(
      points: _officialPoints,
      userLatitude: userLat,
      userLongitude: userLng,
    );
  }

  SafeMeetPoint getPointById(int id) {
    ensureInitialized();
    return _officialPoints.firstWhere(
      (p) => p.id == id,
      orElse: () => _officialPoints.first,
    );
  }

  List<Meetup> getAllMeetups() {
    ensureInitialized();
    _checkOverdueMeetups();
    return List.unmodifiable(_meetups);
  }

  List<Meetup> getMeetupsAsRequester() {
    ensureInitialized();
    _checkOverdueMeetups();
    return _meetups.where((m) => m.requesterId == currentUserId).toList();
  }

  List<Meetup> getMeetupsAsOwner() {
    ensureInitialized();
    _checkOverdueMeetups();
    return _meetups.where((m) => m.ownerId == currentUserId).toList();
  }

  Meetup? getNextConfirmedMeetup() {
    ensureInitialized();
    _checkOverdueMeetups();
    final confirmed =
        _meetups
            .where(
              (m) =>
                  m.isDikonfirmasi &&
                  (m.requesterId == currentUserId ||
                      m.ownerId == currentUserId),
            )
            .toList()
          ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
    return confirmed.isEmpty ? null : confirmed.first;
  }

  Meetup? getMeetupById(int id) {
    ensureInitialized();
    _checkOverdueMeetups();
    try {
      return _meetups.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  ValidationResult validateMeetupTime(DateTime scheduledTime) {
    final now = DateTime.now();

    final minTime = now.add(const Duration(hours: 1));
    if (scheduledTime.isBefore(minTime)) {
      final diffMinutes = scheduledTime.difference(now).inMinutes;
      return ValidationResult(
        isValid: false,
        message:
            'Waktu pertemuan tidak valid ($diffMinutes menit lagi). Jadwal minimal 1 jam dari waktu pengajuan.',
      );
    }

    final maxTime = now.add(const Duration(days: 14));
    if (scheduledTime.isAfter(maxTime)) {
      return ValidationResult(
        isValid: false,
        message: 'Waktu pertemuan maksimal 14 hari ke depan.',
      );
    }

    return ValidationResult(isValid: true);
  }

  Future<Meetup> createMeetup({
    required int itemId,
    required String itemTitle,
    String itemCategory = 'Perlengkapan Kuliah',
    String itemPrice = 'Rp 100.000',
    String itemType = 'Jual',
    required int ownerId,
    required String ownerName,
    String ownerNim = '',
    required SafeMeetPoint safeMeetPoint,
    required DateTime scheduledTime,
    String notes = '',
    int? dealId,
    int? claimId,
  }) async {
    ensureInitialized();

    if (ownerId == currentUserId) {
      throw ValidationException(
        'Kamu tidak dapat mengajukan pertemuan untuk barang milikmu sendiri.',
      );
    }

    final timeValidation = validateMeetupTime(scheduledTime);
    if (!timeValidation.isValid) {
      throw ValidationException(timeValidation.message!);
    }

    if (await Backend.isOnline()) {
      await _ensureServerPoint(safeMeetPoint);
      return _remote(
        () => Backend.client.post(
          '/meetups',
          body: {
            if (dealId != null)
              'deal_id': dealId
            else if (claimId != null)
              'claim_id': claimId
            else
              'item_id': itemId,
            'point_id': safeMeetPoint.id,
            'scheduled_time': scheduledTime.toUtc().toIso8601String(),
            if (notes.isNotEmpty) 'notes': notes,
          },
        ),
      );
    }

    final hasActiveMeetup = _meetups.any(
      (m) =>
          m.itemId == itemId &&
          m.requesterId == currentUserId &&
          (m.isDiajukan || m.isDikonfirmasi),
    );
    if (hasActiveMeetup) {
      throw ValidationException(
        'Kamu sudah memiliki ajakan pertemuan aktif untuk barang ini. Batalkan atau tunggu pertemuan sebelumnya selesai.',
      );
    }

    final newId =
        (_meetups
            .map((e) => e.id)
            .fold(0, (prev, id) => id > prev ? id : prev)) +
        1;

    final newMeetup = Meetup(
      id: newId,
      itemId: itemId,
      itemTitle: itemTitle,
      itemCategory: itemCategory,
      itemPrice: itemPrice,
      itemType: itemType,
      requesterId: currentUserId,
      requesterName: currentUserName,
      requesterNim: currentUserNim,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerNim: ownerNim,
      safeMeetPoint: safeMeetPoint,
      scheduledTime: scheduledTime,
      notes: notes,
      status: 'Diajukan',
      createdAt: DateTime.now(),
      itemStatus: 'Available',
      dealId: dealId,
      claimId: claimId,
    );

    _meetups.insert(0, newMeetup);
    notifyListeners();
    return newMeetup;
  }

  Future<Meetup> updateMeetup({
    required int id,
    required SafeMeetPoint newPoint,
    required DateTime newScheduledTime,
    String? newNotes,
  }) async {
    ensureInitialized();

    if (await Backend.isOnline()) {
      final timeValidation = validateMeetupTime(newScheduledTime);
      if (!timeValidation.isValid) {
        throw ValidationException(timeValidation.message!);
      }
      await _ensureServerPoint(newPoint);
      return _remote(
        () => Backend.client.put(
          '/meetups/$id',
          body: {
            'point_id': newPoint.id,
            'scheduled_time': newScheduledTime.toUtc().toIso8601String(),
            'notes': ?newNotes,
          },
        ),
      );
    }

    final index = _meetups.indexWhere((m) => m.id == id);
    if (index == -1) throw Exception('Pertemuan tidak ditemukan.');

    final existing = _meetups[index];

    if (!existing.isDiajukan) {
      throw ValidationException(
        'Hanya ajakan berstatus "Diajukan" yang dapat diubah.',
      );
    }

    if (existing.requesterId != currentUserId) {
      throw ValidationException(
        'Hanya peminat pembuat ajakan yang berhak mengubah jadwal.',
      );
    }

    final timeValidation = validateMeetupTime(newScheduledTime);
    if (!timeValidation.isValid) {
      throw ValidationException(timeValidation.message!);
    }

    final updated = existing.copyWith(
      safeMeetPoint: newPoint,
      scheduledTime: newScheduledTime,
      notes: newNotes ?? existing.notes,
    );

    _meetups[index] = updated;
    notifyListeners();
    return updated;
  }

  Future<bool> deleteMeetup(int id) async {
    ensureInitialized();

    if (await Backend.isOnline()) {
      try {
        await Backend.client.delete('/meetups/$id');
      } catch (e) {
        throw ValidationException(errorMessageOf(e, fallback: _connectionError));
      }
      _meetups.removeWhere((m) => m.id == id);
      notifyListeners();
      return true;
    }

    final index = _meetups.indexWhere((m) => m.id == id);
    if (index == -1) return false;

    final target = _meetups[index];

    if (target.requesterId != currentUserId) {
      throw ValidationException(
        'Hanya peminat pembuat ajakan yang dapat menghapus ajakan ini.',
      );
    }
    if (!target.isDiajukan) {
      throw ValidationException(
        'Ajakan tidak dapat dihapus karena sudah berstatus ${target.status}.',
      );
    }

    _meetups.removeAt(index);
    notifyListeners();
    return true;
  }

  Future<Meetup> confirmMeetup(int id) async {
    ensureInitialized();

    if (await Backend.isOnline()) {
      final confirmed = await _remote(
        () => Backend.client.put('/meetups/$id/confirm'),
      );
      await refresh();
      return confirmed;
    }

    final index = _meetups.indexWhere((m) => m.id == id);
    if (index == -1) throw Exception('Pertemuan tidak ditemukan.');

    final target = _meetups[index];

    if (target.ownerId != currentUserId &&
        target.requesterId == currentUserId) {
    }

    final confirmed = target.copyWith(
      status: 'Dikonfirmasi',
      itemStatus: target.itemType == 'Jual' ? 'Reserved' : target.itemStatus,
    );
    _meetups[index] = confirmed;

    if (target.itemType == 'Jual') {
      for (var i = 0; i < _meetups.length; i++) {
        if (_meetups[i].id != target.id &&
            _meetups[i].itemId == target.itemId &&
            _meetups[i].isDiajukan) {
          _meetups[i] = _meetups[i].copyWith(
            status: 'Dibatalkan',
            cancellationReason: 'Dibatalkan otomatis karena pemilik menyetujui pertemuan lain',
          );
        }
      }
    }

    notifyListeners();
    return confirmed;
  }

  Future<Meetup> rejectMeetup(
    int id, {
    String reason = 'Ditolak oleh pemilik barang',
  }) async {
    ensureInitialized();

    if (await Backend.isOnline()) {
      return _remote(
        () => Backend.client.put('/meetups/$id/reject', body: {'reason': reason}),
      );
    }

    final index = _meetups.indexWhere((m) => m.id == id);
    if (index == -1) throw Exception('Pertemuan tidak ditemukan.');

    final target = _meetups[index];
    final rejected = target.copyWith(
      status: 'Dibatalkan',
      cancelledBy: 'Pemilik Barang',
      cancellationReason: reason,
    );
    _meetups[index] = rejected;
    notifyListeners();
    return rejected;
  }

  Future<Meetup> cancelMeetup(int id, {required String reason}) async {
    ensureInitialized();

    if (await Backend.isOnline()) {
      return _remote(
        () => Backend.client.put('/meetups/$id/cancel', body: {'reason': reason}),
      );
    }

    final index = _meetups.indexWhere((m) => m.id == id);
    if (index == -1) throw Exception('Pertemuan tidak ditemukan.');

    final target = _meetups[index];

    final cancelled = target.copyWith(
      status: 'Dibatalkan',
      cancelledBy: currentUserName,
      cancellationReason: reason,
      itemStatus: target.itemType == 'Jual'
          ? 'Available'
          : target.itemStatus,
    );

    _meetups[index] = cancelled;
    notifyListeners();
    return cancelled;
  }

  Future<Meetup> completeMeetup(int id) async {
    ensureInitialized();

    if (await Backend.isOnline()) {
      await refresh();
      final meetup = getMeetupById(id);
      if (meetup == null) throw Exception('Pertemuan tidak ditemukan.');
      return meetup;
    }

    final index = _meetups.indexWhere((m) => m.id == id);
    if (index == -1) throw Exception('Pertemuan tidak ditemukan.');

    final target = _meetups[index];
    final completed = target.copyWith(
      status: 'Selesai',
      itemStatus: 'Completed',
    );

    _meetups[index] = completed;
    notifyListeners();
    return completed;
  }

  void _checkOverdueMeetups() {
    if (_onlineMode) return;
    final now = DateTime.now();
    for (var i = 0; i < _meetups.length; i++) {
      final m = _meetups[i];
      if (m.isDiajukan && m.scheduledTime.isBefore(now)) {
        _meetups[i] = m.copyWith(
          status: 'Dibatalkan',
          cancellationReason:
              'Waktu pertemuan telah terlewati tanpa konfirmasi',
        );
      }
    }
  }
}

class ValidationResult {
  final bool isValid;
  final String? message;
  ValidationResult({required this.isValid, this.message});
}

class ValidationException implements Exception {
  final String message;
  ValidationException(this.message);
  @override
  String toString() => message;
}
