import 'package:clan_test/services/deals_service.dart';
import 'package:flutter/foundation.dart';

/// Holds home screen products and pagination. Persists across tab switches so
/// home does not reload when navigating to cart and back.
class HomeProductsController extends ChangeNotifier {
  HomeProductsController({
    DealsService? dealsService,
  }) : _dealsService = dealsService ?? DealsService();

  final DealsService _dealsService;

  final List<Map<String, String>> _products = [];
  int _page = 0;
  bool _hasMore = true;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _loadError;
  bool _isNetworkError = false;

  List<Map<String, String>> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get loadError => _loadError;
  bool get isNetworkError => _isNetworkError;
  bool get hasError => _loadError != null;

  void _clearError() {
    _loadError = null;
    _isNetworkError = false;
  }

  /// Load first page only if list is empty (so back-from-cart does not refetch).
  /// Does not gate on connectivity check so release builds load reliably;
  /// shows "no internet" only when the request actually fails with a network error.
  Future<void> loadInitial() async {
    if (_products.isNotEmpty) return;
    if (_isLoading) return;

    _isLoading = true;
    _clearError();
    notifyListeners();

    try {
      final result = await _dealsService.fetchDealsPage(page: 1);
      _products.clear();
      _products.addAll(result.list);
      _page = 1;
      _hasMore = result.hasMore;
    } catch (e) {
      final msg = e.toString();
      final isNetwork = msg.contains('SocketException') ||
          msg.contains('Failed host lookup') ||
          msg.contains('Connection') ||
          msg.contains('timed out') ||
          msg.contains('Timeout') ||
          msg.contains('Handshake') ||
          msg.contains('Certificate');
      _loadError = isNetwork
          ? 'No internet connection. Please check your network and try again.'
          : 'Something went wrong. Please try again.';
      _isNetworkError = isNetwork;
      _products.clear();
      _page = 0;
      _hasMore = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load next page (pagination). Call when user scrolls near bottom.
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _page + 1;
      final result = await _dealsService.fetchDealsPage(page: nextPage);
      _products.addAll(result.list);
      _page = nextPage;
      _hasMore = result.hasMore;
    } catch (_) {
      _hasMore = false;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Pull-to-refresh: clear and load from page 1.
  Future<void> refresh() async {
    _clearError();
    _products.clear();
    _page = 0;
    _hasMore = true;
    _isLoading = true;
    _isLoadingMore = false;
    notifyListeners();

    try {
      final result = await _dealsService.fetchDealsPage(page: 1);
      _products.addAll(result.list);
      _page = 1;
      _hasMore = result.hasMore;
    } catch (e) {
      final msg = e.toString();
      final isNetwork = msg.contains('SocketException') ||
          msg.contains('Failed host lookup') ||
          msg.contains('Connection') ||
          msg.contains('timed out') ||
          msg.contains('Timeout') ||
          msg.contains('Handshake') ||
          msg.contains('Certificate');
      _loadError = isNetwork
          ? 'No internet connection. Please check your network and try again.'
          : 'Something went wrong. Please try again.';
      _isNetworkError = isNetwork;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Retry after error or no network. Clears error and loads from page 1.
  Future<void> retry() async {
    _clearError();
    _products.clear();
    _page = 0;
    _hasMore = true;
    await loadInitial();
  }
}
