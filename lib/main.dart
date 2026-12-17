import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'services/barter_service.dart';
import 'services/connectivity_service.dart';
import 'services/home_service.dart';
import 'services/notification_center.dart';
import 'services/notification_service.dart';
import 'services/push_service.dart';
import 'theme/app_theme.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/barter_view_model.dart';
import 'viewmodels/grant_claim_viewmodel.dart';
import 'viewmodels/handover_view_model.dart';
import 'viewmodels/home_view_model.dart';
import 'viewmodels/item_viewmodel.dart';
import 'viewmodels/social_grant_viewmodel.dart';
import 'views/hibah/ajukan_klaim_screen.dart';
import 'views/hibah/daftar_detail_klaim_screen.dart';
import 'views/hibah/katalog_hibah_screen.dart';
import 'views/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await NotificationService.init();
  await PushService.init();
  await ConnectivityService.instance.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(HomeService())..loadLatestListings(),
        ),
        ChangeNotifierProvider(create: (_) => ItemViewModel()),
        ChangeNotifierProvider(
          create: (_) => HandoverViewModel()..loadInitialData(),
        ),
        ChangeNotifierProvider(
          create: (_) => BarterViewModel(BarterService())..loadInitialData(),
        ),
        ChangeNotifierProvider(create: (_) => SocialGrantViewModel()),
        ChangeNotifierProvider(create: (_) => GrantClaimViewModel()),
        ChangeNotifierProvider(create: (_) => NotificationCenter()),
        ChangeNotifierProvider.value(value: ConnectivityService.instance),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampuShift',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
      routes: {
        '/katalog-hibah': (context) => const KatalogHibahScreen(),
        '/ajukan-klaim': (context) => const AjukanKlaimScreen(),
        '/kelola-klaim': (context) => const DaftarDetailKlaimScreen(),
      },
    );
  }
}
