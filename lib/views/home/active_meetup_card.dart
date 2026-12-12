import 'package:flutter/material.dart';

import '../../core/app_tabs.dart';
import '../../models/handover_token_model.dart';
import '../../models/meetup.dart';
import '../../services/meetup_repository.dart';
import '../../shared/widgets/shared_widgets.dart';
import '../../theme/app_tokens.dart';
import '../handover/serah_terima_qr_screen.dart';
import '../safe_meet/my_meetups_screen.dart';

/// Kartu pertemuan terkonfirmasi terdekat dengan desain bersih dan pintasan
/// langsung ke sesi QR serah terima atau jadwal pertemuan.
class ActiveMeetupCard extends StatelessWidget {
  const ActiveMeetupCard({super.key, this.onSelectTab});

  final ValueChanged<int>? onSelectTab;

  @override
  Widget build(BuildContext context) {
    final repository = MeetupRepository();
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final meetup = repository.getNextConfirmedMeetup();
        return _buildMeetupCardContent(context, meetup);
      },
    );
  }

  Widget _buildMeetupCardContent(BuildContext context, Meetup? meetup) {
    final hasMeetup = meetup != null;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: AppRadius.small,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.qr_code_2_rounded,
                      color: AppColors.primary,
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'SERAH TERIMA QR',
                      style: TextStyle(
                        color: AppColors.onPrimaryContainer,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (hasMeetup)
                const StatusBadge(status: 'Dikonfirmasi', compact: true)
              else
                const Text(
                  'Belum ada jadwal',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            meetup?.itemTitle ?? 'Belum ada pertemuan terkonfirmasi',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                hasMeetup
                    ? Icons.location_on_outlined
                    : Icons.info_outline_rounded,
                color: hasMeetup ? AppColors.primary : AppColors.textSecondary,
                size: 15,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  hasMeetup
                      ? '${meetup.safeMeetPoint.name} • ${meetup.formattedShortDateTime}'
                      : 'Sesi QR otomatis aktif setelah pemilik mengonfirmasi jadwal pertemuan.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: hasMeetup
                ? ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SerahTerimaQrScreen(
                            meetupDetail: MeetupDetailModel.fromMeetup(
                              meetup,
                              viewerId: MeetupRepository.currentUserId,
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code_rounded, size: 18),
                    label: const Text('Buka Sesi QR Serah Terima'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: () {
                      if (onSelectTab != null) {
                        onSelectTab!(AppTabs.meetups);
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyMeetupsScreen(),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.event_note_rounded, size: 18),
                    label: const Text('Lihat Jadwal Pertemuan Saya'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
