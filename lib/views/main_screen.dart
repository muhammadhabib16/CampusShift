import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_tabs.dart';
import '../models/user.dart';
import '../services/connectivity_service.dart';
import '../services/meetup_repository.dart';
import '../services/notification_center.dart';
import '../shared/widgets/offline_banner.dart';
import '../theme/app_tokens.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/barter_view_model.dart';
import '../viewmodels/grant_claim_viewmodel.dart';
import '../viewmodels/handover_view_model.dart';
import '../viewmodels/home_view_model.dart';
import '../viewmodels/item_viewmodel.dart';
import 'barter/barter_list_screen.dart';
import 'home_screen.dart';
import 'listing/catalog_screen.dart';
import 'profile_screen.dart';
import 'safe_meet/my_meetups_screen.dart';

/// Kerangka utama setelah login: lima tab dengan navigasi bawah yang jelas
/// dan transisi halus antar tab sambil mempertahankan state tiap layar.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = AppTabs.home;
  NotificationCenter? _notifications;
  late final AnimationController _tabFadeController;
  late final Animation<double> _tabFadeAnimation;

  late final List<Widget> _screens = [
    HomeScreen(onSelectTab: _selectTab),
    const CatalogScreen(),
    BarterListScreen(onSelectTab: _selectTab),
    const MyMeetupsScreen(isTabRoot: true),
    ProfileScreen(onSelectTab: _selectTab),
  ];

  @override
  void initState() {
    super.initState();
    _tabFadeController = AnimationController(
      vsync: this,
      duration: AppDurations.quick,
      value: 1.0,
    );
    _tabFadeAnimation = CurvedAnimation(
      parent: _tabFadeController,
      curve: AppDurations.inCurve,
    );

    final user = context.read<AuthViewModel>().currentUser;

    // Harus sebelum frame pertama: layar pertemuan membaca ID ini saat build.
    if (user != null) _bindMeetupUser(user);

    ConnectivityService.instance.onReconnect = _reloadAfterReconnect;

    // ViewModel memanggil notifyListeners, jadi ditunda setelah build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HomeViewModel>().loadLatestListings();
      if (user != null) _loadSignedInData(user);
    });
  }

  @override
  void dispose() {
    _tabFadeController.dispose();
    if (ConnectivityService.instance.onReconnect == _reloadAfterReconnect) {
      ConnectivityService.instance.onReconnect = null;
    }
    _notifications
      ?..stop()
      ..onSelectTab = null;
    super.dispose();
  }

  /// Pertemuan dicatat atas nama pengguna yang login. Pada mode uji tanpa
  /// server, nilai bawaan repository tetap dipakai.
  void _bindMeetupUser(User user) {
    MeetupRepository.setCurrentUser(
      id: int.tryParse(user.id) ?? MeetupRepository.currentUserId,
      name: user.fullName,
      nim: user.nim,
    );
  }

  /// Data milik pengguna. ViewModel bisa dibuat sebelum login, sehingga
  /// dimuat ulang di sini dari server.
  void _loadSignedInData(User user) {
    context.read<AuthViewModel>().refreshProfile();
    MeetupRepository().refresh();
    context.read<ItemViewModel>().fetchMyItems();
    context.read<BarterViewModel>().loadInitialData();
    context.read<HandoverViewModel>().loadInitialData(int.tryParse(user.id));
    context.read<GrantClaimViewModel>().setCurrentUser(
      userId: user.id,
      userName: user.fullName,
    );
    _notifications = context.read<NotificationCenter>()
      ..onSelectTab = _selectTab
      ..start(user.id);
  }

  void _reloadAfterReconnect() {
    if (!mounted) return;
    context.read<HomeViewModel>().loadLatestListings();
    context.read<ItemViewModel>().fetchCatalog();
    if (context.read<AuthViewModel>().currentUser == null) return;
    MeetupRepository().refresh();
    context.read<ItemViewModel>().fetchMyItems();
    context.read<BarterViewModel>().loadInitialData();
    _notifications?.refresh();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex || index < 0 || index >= _screens.length) {
      return;
    }
    setState(() => _selectedIndex = index);
    _tabFadeController.forward(from: 0.72);
  }

  Widget _badgedIcon(IconData icon, int count) {
    if (count <= 0) return Icon(icon);
    return Badge(
      label: Text(count > 9 ? '9+' : '$count'),
      backgroundColor: AppColors.primary,
      textColor: AppColors.onPrimary,
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final barterIncoming = context
        .watch<BarterViewModel>()
        .receivedDeals
        .where((d) => d.status == 'Menunggu Konfirmasi' || d.status == 'Diajukan')
        .length;
    final meetupRepo = MeetupRepository();

    return Scaffold(
      body: FadeTransition(
        opacity: _tabFadeAnimation,
        child: IndexedStack(index: _selectedIndex, children: _screens),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const OfflineBanner(),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.outline)),
            ),
            child: ListenableBuilder(
              listenable: meetupRepo,
              builder: (context, _) {
                final activeMeetups = meetupRepo
                    .getAllMeetups()
                    .where(
                      (m) =>
                          (m.isDiajukan || m.isDikonfirmasi) &&
                          (m.requesterId == MeetupRepository.currentUserId ||
                              m.ownerId == MeetupRepository.currentUserId),
                    )
                    .length;

                return NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectTab,
                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Beranda',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.grid_view_outlined),
                      selectedIcon: Icon(Icons.grid_view_rounded),
                      label: 'Katalog',
                    ),
                    NavigationDestination(
                      icon: _badgedIcon(
                        Icons.swap_horiz_outlined,
                        barterIncoming,
                      ),
                      selectedIcon: _badgedIcon(
                        Icons.swap_horiz_rounded,
                        barterIncoming,
                      ),
                      label: 'Barter',
                    ),
                    NavigationDestination(
                      icon: _badgedIcon(
                        Icons.event_note_outlined,
                        activeMeetups,
                      ),
                      selectedIcon: _badgedIcon(
                        Icons.event_note_rounded,
                        activeMeetups,
                      ),
                      label: 'Pertemuan',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.person_outlined),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profil',
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
