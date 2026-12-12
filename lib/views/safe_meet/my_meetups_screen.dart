import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../models/meetup.dart';
import '../../services/maps_launcher_service.dart';
import '../../services/meetup_repository.dart';
import '../../shared/widgets/shared_widgets.dart';
import '../../theme/app_tokens.dart';
import '../../utils/formatters.dart';
import '../handover/handover_meetup_list_screen.dart';
import '../handover/qr_scanner_screen.dart';
import '../handover/serah_terima_qr_screen.dart';
import 'meetup_detail_screen.dart';
import 'meetup_form_screen.dart';
import 'safe_meet_directory_screen.dart';
import '../../utils/error_message.dart';

class MyMeetupsScreen extends StatefulWidget {
  const MyMeetupsScreen({super.key, this.isTabRoot = false});

  /// True saat layar ini dipasang sebagai tab di [MainScreen] agar tidak
  /// menampilkan tombol kembali yang membingungkan.
  final bool isTabRoot;

  @override
  State<MyMeetupsScreen> createState() => _MyMeetupsScreenState();
}

class _MyMeetupsScreenState extends State<MyMeetupsScreen>
    with SingleTickerProviderStateMixin {
  final MeetupRepository _repository = MeetupRepository();
  late TabController _tabController;

  bool _isViewingAsRequester = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _repository.addListener(_refresh);
    _repository.refresh();
  }

  @override
  void dispose() {
    _repository.removeListener(_refresh);
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _handleDelete(Meetup meetup) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus Ajakan Pertemuan?',
      message:
          'Ajakan yang masih Diajukan akan dihapus secara permanen dan hilang dari daftar kedua pihak.',
      confirmLabel: 'Hapus Permanen',
      cancelLabel: AppStrings.cancel,
      destructive: true,
      confirmIcon: Icons.delete_outline,
    );

    if (!confirmed) return;
    try {
      final success = await _repository.deleteMeetup(meetup.id);
      if (!mounted || !success) return;
      AppSnackBar.showSuccess(
        context,
        'Ajakan pertemuan berhasil dihapus permanen.',
      );
      _refresh();
    } catch (e) {
      if (mounted) AppSnackBar.showError(context, errorMessageOf(e));
    }
  }

  /// FR-08: Pemilik menolak ajakan (status Ditolak).
  Future<void> _handleReject(Meetup meetup) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Tolak Ajakan Pertemuan?',
      message:
          'Ajakan dari ${meetup.requesterName} untuk "${meetup.itemTitle}" akan ditolak.',
      confirmLabel: 'Tolak Ajakan',
      cancelLabel: AppStrings.cancel,
      destructive: true,
      confirmIcon: Icons.block,
    );
    if (!confirmed) return;
    try {
      await _repository.rejectMeetup(meetup.id);
      if (!mounted) return;
      AppSnackBar.showInfo(context, 'Ajakan pertemuan ditolak.');
      _refresh();
    } catch (e) {
      if (mounted) AppSnackBar.showError(context, errorMessageOf(e));
    }
  }

  Future<void> _handleConfirm(Meetup meetup) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Konfirmasi Jadwal Pertemuan?',
      message:
          'Menyetujui pertemuan di ${meetup.safeMeetPoint.name} pada ${meetup.formattedShortDateTime}.\n\n'
          'Barang akan berstatus "Reserved" dan ajakan pertemuan lain untuk barang ini otomatis Dibatalkan.',
      confirmLabel: 'Konfirmasi',
      cancelLabel: 'Kembali',
      confirmIcon: Icons.check_circle_outline,
    );

    if (!confirmed) return;
    try {
      await _repository.confirmMeetup(meetup.id);
      if (!mounted) return;
      AppSnackBar.showSuccess(
        context,
        meetup.itemType == 'Jual'
            ? 'Pertemuan Dikonfirmasi! Status barang menjadi Reserved.'
            : 'Pertemuan Dikonfirmasi!',
      );
      _refresh();
    } catch (e) {
      if (mounted) AppSnackBar.showError(context, errorMessageOf(e));
    }
  }

  Future<void> _handleCancel(Meetup meetup) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Batalkan Pertemuan?',
      message: meetup.itemType == 'Jual'
          ? 'Membatalkan pertemuan yang telah dikonfirmasi akan mengembalikan status barang menjadi "Available".'
          : 'Pertemuan dibatalkan; kesepakatan ${meetup.itemType} tetap berlaku dan kamu dapat mengajukan jadwal baru.',
      confirmLabel: 'Batalkan Pertemuan',
      cancelLabel: 'Tutup',
      destructive: true,
      confirmIcon: Icons.cancel_outlined,
    );

    if (!confirmed) return;
    try {
      await _repository.cancelMeetup(
        meetup.id,
        reason: 'Dibatalkan oleh pengguna dari daftar pertemuan',
      );
      if (!mounted) return;
      AppSnackBar.showInfo(
        context,
        meetup.itemType == 'Jual'
            ? 'Pertemuan dibatalkan. Status barang kembali "Available".'
            : 'Pertemuan dibatalkan.',
      );
      _refresh();
    } catch (e) {
      if (mounted) AppSnackBar.showError(context, errorMessageOf(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.isTabRoot,
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Jadwal Pertemuan',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
        ),
        actions: [
          IconButton(
            tooltip: 'Peta Titik Safe-Meet',
            icon: const Icon(Icons.map_outlined, color: AppColors.primary),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const SafeMeetDirectoryScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Serah Terima QR',
            icon: const Icon(Icons.qr_code_2_rounded, color: AppColors.primary),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const HandoverMeetupListScreen(),
                ),
              );
            },
          ),
          const NotificationBell(),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Diajukan'),
            Tab(text: 'Dikonfirmasi'),
            Tab(text: 'Selesai/Batal'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Pemilih peran yang jelas (Peminat vs Pemilik Barang)
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildRolePill(
                    label: 'Sebagai Peminat',
                    icon: Icons.person_outline_rounded,
                    selected: _isViewingAsRequester,
                    onTap: () => setState(() => _isViewingAsRequester = true),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _buildRolePill(
                    label: 'Sebagai Pemilik',
                    icon: Icons.storefront_outlined,
                    selected: !_isViewingAsRequester,
                    onTap: () => setState(() => _isViewingAsRequester = false),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.outline),
          Expanded(
            child: ListenableBuilder(
              listenable: _repository,
              builder: (context, _) {
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMeetupList(null),
                    _buildMeetupList('Diajukan'),
                    _buildMeetupList('Dikonfirmasi'),
                    _buildMeetupList('Selesai', includeCancelled: true),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRolePill({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: AppDurations.quick,
      curve: AppDurations.inCurve,
      decoration: BoxDecoration(
        color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
        borderRadius: AppRadius.pill,
        border: Border.all(
          color: selected ? AppColors.primary : Colors.transparent,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pill,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? AppColors.onPrimaryContainer
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? AppColors.onPrimaryContainer
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMeetupList(
    String? filterStatus, {
    bool includeCancelled = false,
  }) {
    List<Meetup> list = _isViewingAsRequester
        ? _repository.getMeetupsAsRequester()
        : _repository.getMeetupsAsOwner();

    if (filterStatus != null) {
      if (includeCancelled) {
        list = list
            .where((m) => m.isSelesai || m.isDibatalkan || m.isDitolak)
            .toList();
      } else {
        list = list.where((m) => m.status == filterStatus).toList();
      }
    }

    if (list.isEmpty) {
      return const EmptyState(
        title: AppStrings.emptyMeetupTitle,
        description: AppStrings.emptyMeetupDesc,
        icon: Icons.event_busy_rounded,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final meetup = list[index];
        return _buildMeetupCard(meetup);
      },
    );
  }

  Widget _buildMeetupCard(Meetup meetup) {
    final isOwner = meetup.ownerId == MeetupRepository.currentUserId;
    final partnerName = isOwner ? meetup.requesterName : meetup.ownerName;
    final partnerRole = isOwner ? 'Peminat' : 'Pemilik';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MeetupDetailScreen(meetupId: meetup.id),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusBadge(status: meetup.status),
              Text(
                meetup.itemPrice,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            meetup.itemTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          UserLink(
            userId: isOwner ? meetup.requesterId : meetup.ownerId,
            name: partnerName,
            prefix: '$partnerRole: ',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const Divider(height: 20, color: AppColors.outline),

          // Waktu dan Lokasi
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  formatTanggalWib(meetup.scheduledTime),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${meetup.safeMeetPoint.name} (${formatJarak(meetup.safeMeetPoint.distanceInMeters)})',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Baris Aksi
          Row(
            children: [
              Expanded(
                child: AppSecondaryButton(
                  label: 'Buka Rute',
                  icon: Icons.directions_rounded,
                  onPressed: () async {
                    await MapsLauncherService.openNavigation(
                      latitude: meetup.safeMeetPoint.latitude,
                      longitude: meetup.safeMeetPoint.longitude,
                      destinationTitle: meetup.safeMeetPoint.name,
                    );
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (meetup.isDiajukan && isOwner) ...[
                Expanded(
                  child: AppPrimaryButton(
                    label: 'Konfirmasi',
                    icon: Icons.check_circle_outline,
                    onPressed: () => _handleConfirm(meetup),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton(
                  tooltip: 'Tolak Ajakan',
                  icon: const Icon(Icons.block, color: AppColors.error),
                  onPressed: () => _handleReject(meetup),
                ),
              ] else if (meetup.isDiajukan && !isOwner) ...[
                Expanded(
                  child: AppSecondaryButton(
                    label: 'Ubah Jadwal',
                    icon: Icons.edit_calendar_rounded,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MeetupFormScreen(
                            existingMeetup: meetup,
                            itemId: meetup.itemId,
                            itemTitle: meetup.itemTitle,
                            itemPrice: meetup.itemPrice,
                            itemType: meetup.itemType,
                            ownerId: meetup.ownerId,
                            ownerName: meetup.ownerName,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton(
                  tooltip: 'Hapus Ajakan',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  onPressed: () => _handleDelete(meetup),
                ),
              ] else if (meetup.isDikonfirmasi) ...[
                Expanded(
                  child: AppPrimaryButton(
                    label: 'QR Serah Terima',
                    icon: Icons.qr_code_2_rounded,
                    onPressed: () {
                      if (isOwner) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SerahTerimaQrScreen(meetup: meetup),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                QrScannerScreen(targetMeetup: meetup),
                          ),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  tooltip: 'Batalkan Pertemuan',
                  icon: const Icon(
                    Icons.cancel_outlined,
                    color: AppColors.error,
                  ),
                  onPressed: () => _handleCancel(meetup),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
