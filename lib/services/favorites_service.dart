import 'package:clan_test/model/favorite_item.dart';
import 'package:clan_test/services/storage_service.dart';
import 'package:clan_test/utils/logger.dart';

class FavoritesService {
  final StorageService _storageService = StorageService();

  String _getFavoritesCacheKey(String userId) => 'favorites_cache_$userId';

  Future<bool> addToFavorites(String userId, FavoriteItem item) async {
    try {
      final cacheKey = _getFavoritesCacheKey(userId);
      final cached = await getCachedFavorites(userId);
      if (cached.any((e) => e.productId == item.productId)) return true;
      final id = item.id.isEmpty
          ? 'local_${DateTime.now().millisecondsSinceEpoch}'
          : item.id;
      final newItem = FavoriteItem(
        id: id,
        productId: item.productId,
        name: item.name,
        imageUrl: item.imageUrl,
        price: item.price,
        timestamp: item.timestamp,
      );
      cached.add(newItem);
      await _storageService.saveJsonList(
        cacheKey,
        cached.map((e) => e.toMap()).toList(),
      );
      return true;
    } catch (e) {
      AppLogger.error('Error adding to favorites', e);
      return false;
    }
  }

  Future<bool> removeFromFavorites(String userId, String favoriteItemId) async {
    try {
      final cacheKey = _getFavoritesCacheKey(userId);
      final cached = await getCachedFavorites(userId);
      cached.removeWhere((e) => e.id == favoriteItemId);
      await _storageService.saveJsonList(
        cacheKey,
        cached.map((e) => e.toMap()).toList(),
      );
      return true;
    } catch (e) {
      AppLogger.error('Error removing from favorites', e);
      return false;
    }
  }

  Future<bool> removeByProductId(String userId, String productId) async {
    try {
      final cacheKey = _getFavoritesCacheKey(userId);
      final cached = await getCachedFavorites(userId);
      cached.removeWhere((e) => e.productId == productId);
      await _storageService.saveJsonList(
        cacheKey,
        cached.map((e) => e.toMap()).toList(),
      );
      return true;
    } catch (e) {
      AppLogger.error('Error removing from favorites by productId', e);
      return false;
    }
  }

  Future<bool> isFavorite(String userId, String productId) async {
    try {
      final cached = await getCachedFavorites(userId);
      return cached.any((item) => item.productId == productId);
    } catch (e) {
      AppLogger.error('Error checking if favorite', e);
      return false;
    }
  }

  Future<bool> clearFavorites(String userId) async {
    try {
      await _storageService.saveJsonList(_getFavoritesCacheKey(userId), []);
      return true;
    } catch (e) {
      AppLogger.error('Error clearing favorites', e);
      return false;
    }
  }

  Stream<List<FavoriteItem>> getFavoritesStream(String userId) {
    return Stream.fromFuture(getFavorites(userId));
  }

  Future<List<FavoriteItem>> getFavorites(String userId) async {
    try {
      return await getCachedFavorites(userId);
    } catch (e) {
      AppLogger.error('Error getting favorites', e);
      return [];
    }
  }

  Future<List<FavoriteItem>> getCachedFavorites(String userId) async {
    try {
      final cacheKey = _getFavoritesCacheKey(userId);
      final cachedData = await _storageService.readJsonList(cacheKey);
      if (cachedData == null) return [];
      return cachedData.map((map) => FavoriteItem.fromMap(map)).toList();
    } catch (e) {
      AppLogger.error('Error getting cached favorites', e);
      return [];
    }
  }

  Future<void> syncFavoritesToFirestore(String userId) async {}
}
