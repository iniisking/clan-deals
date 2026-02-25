import 'package:clan_test/model/favorite_item.dart';
import 'package:clan_test/services/auth_service.dart';
import 'package:clan_test/services/favorites_service.dart';
import 'package:clan_test/utils/logger.dart';
import 'package:flutter/foundation.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController({
    required FavoritesService favoritesService,
    required AuthService authService,
  })  : _favoritesService = favoritesService,
        _authService = authService;

  final FavoritesService _favoritesService;
  final AuthService _authService;

  List<FavoriteItem> _favoriteItems = [];
  bool _isLoading = false;
  final bool _isSyncing = false;

  List<FavoriteItem> get favoriteItems => _favoriteItems;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  int get favoritesCount => _favoriteItems.length;

  /// Load favorites from cache (SharedPreferences). Works for guest via effective UID.
  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      final uid = await _authService.getEffectiveUid();
      _favoriteItems = await _favoritesService.getFavorites(uid);
    } catch (e) {
      AppLogger.error('Error loading favorites', e);
      _favoriteItems = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Listen to favorites changes. Works for guest via effective UID.
  Future<void> startListening() async {
    final uid = await _authService.getEffectiveUid();
    _favoritesService.getFavoritesStream(uid).listen(
      (items) {
        _favoriteItems = items;
        notifyListeners();
      },
      onError: (e) {
        AppLogger.error('Error listening to favorites', e);
      },
    );
  }

  /// Add product to favorites. Works for guest via SharedPreferences.
  Future<bool> addToFavorites({
    required String productId,
    required String name,
    required String imageUrl,
    required double price,
  }) async {
    final uid = await _authService.getEffectiveUid();
    final item = FavoriteItem(
      id: '',
      productId: productId,
      name: name,
      imageUrl: imageUrl,
      price: price,
      timestamp: DateTime.now(),
    );

    try {
      final success = await _favoritesService.addToFavorites(uid, item);
      if (success) await loadFavorites();
      return success;
    } catch (e) {
      AppLogger.error('Error adding to favorites', e);
      return false;
    }
  }

  /// Remove product from favorites
  Future<bool> removeFavorite(String favoriteItemId) async {
    final uid = await _authService.getEffectiveUid();
    try {
      final success = await _favoritesService.removeFromFavorites(
        uid,
        favoriteItemId,
      );
      if (success) {
        _favoriteItems.removeWhere((item) => item.id == favoriteItemId);
        notifyListeners();
        await loadFavorites();
      }
      return success;
    } catch (e) {
      AppLogger.error('Error removing favorite', e);
      return false;
    }
  }

  /// Remove product from favorites by productId
  Future<bool> removeByProductId(String productId) async {
    final uid = await _authService.getEffectiveUid();
    try {
      final success = await _favoritesService.removeByProductId(
        uid,
        productId,
      );
      if (success) {
        _favoriteItems.removeWhere((item) => item.productId == productId);
        notifyListeners();
        await loadFavorites();
      }
      return success;
    } catch (e) {
      AppLogger.error('Error removing favorite by productId', e);
      return false;
    }
  }

  /// Toggle favorite status (add if not favorite, remove if favorite)
  Future<bool> toggleFavorite({
    required String productId,
    required String name,
    required String imageUrl,
    required double price,
  }) async {
    final isFavorite = await isProductFavorite(productId);

    if (isFavorite) {
      return await removeByProductId(productId);
    } else {
      return await addToFavorites(
        productId: productId,
        name: name,
        imageUrl: imageUrl,
        price: price,
      );
    }
  }

  /// Check if product is in favorites
  Future<bool> isProductFavorite(String productId) async {
    try {
      if (_favoriteItems.any((item) => item.productId == productId)) {
        return true;
      }
      final uid = await _authService.getEffectiveUid();
      return await _favoritesService.isFavorite(uid, productId);
    } catch (e) {
      AppLogger.error('Error checking if favorite', e);
      return false;
    }
  }

  /// Clear all favorites
  Future<bool> clearFavorites() async {
    final uid = await _authService.getEffectiveUid();
    try {
      final success = await _favoritesService.clearFavorites(uid);
      if (success) {
        _favoriteItems = [];
        notifyListeners();
      }
      return success;
    } catch (e) {
      AppLogger.error('Error clearing favorites', e);
      return false;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
