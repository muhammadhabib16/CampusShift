import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityService extends ChangeNotifier {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  bool _isOffline = false;
  bool _justReconnected = false;
  bool _initialized = false;
  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _reconnectedTimer;

  VoidCallback? onReconnect;

  bool get isOffline => _isOffline;

  bool get justReconnected => _justReconnected;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final connectivity = Connectivity();
      _apply(await connectivity.checkConnectivity());
      _sub = connectivity.onConnectivityChanged.listen(_apply);
    } catch (e) {
      debugPrint('ConnectivityService.init gagal: $e');
    }
  }

  void _apply(List<ConnectivityResult> results) {
    final hasNetwork = results.any((r) => r != ConnectivityResult.none);
    _setOffline(!hasNetwork);
  }

  void reportNetworkFailure() => _setOffline(true);

  void reportOnline() => _setOffline(false);

  void _setOffline(bool offline) {
    if (_isOffline == offline) return;
    final wasOffline = _isOffline;
    _isOffline = offline;

    _reconnectedTimer?.cancel();
    if (wasOffline && !offline) {
      _justReconnected = true;
      _reconnectedTimer = Timer(const Duration(seconds: 3), () {
        _justReconnected = false;
        notifyListeners();
      });
      onReconnect?.call();
    } else {
      _justReconnected = false;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _reconnectedTimer?.cancel();
    super.dispose();
  }
}
