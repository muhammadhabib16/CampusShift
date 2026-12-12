import 'package:flutter/material.dart';

import '../../core/app_tabs.dart';
import '../../shared/widgets/shared_widgets.dart';
import '../../theme/app_tokens.dart';
import '../handover/handover_meetup_list_screen.dart';
import '../handover/riwayat_transaksi_screen.dart';
import '../katalog_hibah_screen.dart';
import '../listing/add_listing_screen.dart';
import '../safe_meet/my_meetups_screen.dart';
import '../safe_meet/safe_meet_directory_screen.dart';

/// Kartu sapaan pengguna dan pusat navigasi cepat ke seluruh fitur utama
/// CampuShift (Modul 1–4) dalam satu ketukan.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key, required this.displayName, this.onSelectTab});

  final String displayName;
  final ValueChanged<int>? onSelectTab;

  @override
  Widget build(BuildContext context) {
    final actions = <_QuickActionData>[
      _QuickActionData(
        icon: Icons.add_box_rounded,
        label: 'Jual',
        color: AppColors.primary,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddListingScreen()),
          );
        },
      ),
      _QuickActionData(
        icon: Icons.grid_view_rounded,
        label: 'Katalog',
        color: const Color(0xFF1D4ED8),
        onTap: () => onSelectTab?.call(AppTabs.catalog),
      ),
      _QuickActionData(
        icon: Icons.swap_horiz_rounded,
        label: 'Barter',
        color: AppColors.accent,
        onTap: () => onSelectTab?.call(AppTabs.barter),
      ),
      _QuickActionData(
        icon: Icons.volunteer_activism_rounded,
        label: 'Hibah',
        color: const Color(0xFF6D28D9),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const KatalogHibahScreen()),
          );
        },
      ),
      _QuickActionData(
        icon: Icons.shield_rounded,
        label: 'Titik Temu',
        color: const Color(0xFF047857),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SafeMeetDirectoryScreen()),
          );
        },
      ),
      _QuickActionData(
        icon: Icons.event_note_rounded,
        label: 'Jadwal',
        color: const Color(0xFF0284C7),
        onTap: () {
          if (onSelectTab != null) {
            onSelectTab!(AppTabs.meetups);
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyMeetupsScreen()),
            );
          }
        },
      ),
      _QuickActionData(
        icon: Icons.qr_code_scanner_rounded,
        label: 'Scan QR',
        color: const Color(0xFF0F766E),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const HandoverMeetupListScreen(),
            ),
          );
        },
      ),
      _QuickActionData(
        icon: Icons.receipt_long_rounded,
        label: 'Riwayat',
        color: const Color(0xFFD97706),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const RiwayatTransaksiScreen()),
          );
        },
      ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primaryContainer,
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat datang kembali,',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.xs,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) =>
                _buildQuickActionItem(actions[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(_QuickActionData action) {
    return InkWell(
      onTap: action.onTap,
      borderRadius: AppRadius.medium,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: action.color.withValues(alpha: 0.1),
              borderRadius: AppRadius.medium,
            ),
            child: Icon(action.icon, color: action.color, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            action.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
}
