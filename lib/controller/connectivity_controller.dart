import 'dart:async';

import 'package:clan_test/services/connectivity_service.dart';
import 'package:clan_test/view/widgets/toast_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Exposes connectivity as a bool to the UI. Uses [ConnectivityService] (call its [ConnectivityService.initialize] from main).
class ConnectivityController extends ChangeNotifier {
  ConnectivityController({ConnectivityService? connectivityService})
      : _connectivityService = connectivityService ?? ConnectivityService() {
    _init();
  }

  final ConnectivityService _connectivityService;
  StreamSubscription<NetworkStatus>? _subscription;

  bool _isConnected = false;
  bool _disposed = false;

  bool get isConnected => _isConnected;

  void _init() {
    _isConnected = _connectivityService.currentStatus == NetworkStatus.connected;
    _subscription = _connectivityService.statusStream.listen(
      (NetworkStatus status) {
        final connected = status == NetworkStatus.connected;
        if (_isConnected != connected) {
          _isConnected = connected;
          _safeNotify();
          _showConnectivityToast(nowConnected: connected);
        }
      },
      onError: (_) {
        final wasConnected = _isConnected;
        _isConnected = false;
        _safeNotify();
        if (wasConnected) _showConnectivityToast(nowConnected: false);
      },
    );
  }

  void _showConnectivityToast({required bool nowConnected}) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;
      if (nowConnected) {
        toastInfo(msg: 'Back online');
      } else {
        toastInfo(msg: 'You are offline');
      }
    });
  }

  void _safeNotify() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_disposed) notifyListeners();
    });
  }

  Future<void> checkConnectivity() async {
    try {
      final connected = await _connectivityService.isConnected();
      if (_isConnected != connected) {
        _isConnected = connected;
        _safeNotify();
        _showConnectivityToast(nowConnected: connected);
      }
    } catch (_) {
      final wasConnected = _isConnected;
      _isConnected = false;
      _safeNotify();
      if (wasConnected) _showConnectivityToast(nowConnected: false);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _connectivityService.dispose();
    super.dispose();
  }
}
