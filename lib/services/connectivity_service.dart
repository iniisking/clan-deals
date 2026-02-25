import 'dart:async';

import 'package:clan_test/utils/logger.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

enum NetworkStatus { connected, disconnected, unknown }

/// Offline-safe connectivity service. Call [initialize] before use (e.g. from main).
class ConnectivityService {
  ConnectivityService();

  final Connectivity _connectivity = Connectivity();
  final StreamController<NetworkStatus> _statusController =
      StreamController<NetworkStatus>.broadcast();

  NetworkStatus _currentStatus = NetworkStatus.unknown;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _initialized = false;

  NetworkStatus get currentStatus => _currentStatus;
  Stream<NetworkStatus> get statusStream => _statusController.stream;
  bool get isInitialized => _initialized;

  /// Call once at app startup (e.g. in main() before runApp). Safe to call when offline.
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      final initialResults = await _connectivity.checkConnectivity();
      _currentStatus = _getStatusFromResults(initialResults);
      _safeAdd(_currentStatus);

      _subscription = _connectivity.onConnectivityChanged.listen(
        (List<ConnectivityResult> results) {
          final newStatus = _getStatusFromResults(results);
          if (newStatus != _currentStatus) {
            _currentStatus = newStatus;
            _safeAdd(_currentStatus);
          }
        },
        onError: (error) {
          AppLogger.error('Connectivity stream error', error);
          _currentStatus = NetworkStatus.unknown;
          _safeAdd(_currentStatus);
        },
        cancelOnError: false,
      );
      _initialized = true;
    } catch (e) {
      AppLogger.error('Failed to initialize connectivity service', e);
      if (kDebugMode) {
        debugPrint(
          '[ConnectivityService] Please restart the app to enable connectivity monitoring',
        );
      }
      _currentStatus = NetworkStatus.unknown;
      _safeAdd(_currentStatus);
      _initialized = false;
    }
  }

  void _safeAdd(NetworkStatus status) {
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  NetworkStatus _getStatusFromResults(List<ConnectivityResult> results) {
    if (results.isEmpty) return NetworkStatus.disconnected;
    for (final result in results) {
      if (result != ConnectivityResult.none) {
        return NetworkStatus.connected;
      }
    }
    return NetworkStatus.disconnected;
  }

  /// Returns true only when [currentStatus] is connected. Safe when offline.
  Future<bool> isConnected() async {
    try {
      final results = await _connectivity.checkConnectivity();
      final status = _getStatusFromResults(results);
      _currentStatus = status;
      return status == NetworkStatus.connected;
    } catch (e) {
      AppLogger.error('Error checking connectivity', e);
      if (e.toString().contains('MissingPluginException')) {
        if (kDebugMode) {
          debugPrint(
            '[ConnectivityService] Plugin not available, assuming connected',
          );
        }
        return true;
      }
      return false;
    }
  }

  void dispose() {
    _subscription?.cancel();
    _statusController.close();
    _initialized = false;
  }
}
