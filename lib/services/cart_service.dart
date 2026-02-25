// ignore_for_file: avoid_types_as_parameter_names

import 'package:clan_test/model/cart_item.dart';
import 'package:clan_test/services/storage_service.dart';
import 'package:clan_test/utils/logger.dart';

class CartService {
  final StorageService _storageService = StorageService();

  String _getCartCacheKey(String userId) => 'cart_cache_$userId';

  Future<bool> addToCart(String userId, CartItem item) async {
    try {
      final cacheKey = _getCartCacheKey(userId);
      final cached = await getCachedCart(userId);
      final same = cached.where((e) =>
          e.productId == item.productId &&
          e.size == item.size &&
          e.color == item.color);
      if (same.isNotEmpty) {
        final idx = cached.indexOf(same.first);
        cached[idx] = same.first.copyWith(
          quantity: same.first.quantity + item.quantity,
        );
      } else {
        final id = item.id.isEmpty
            ? 'local_${DateTime.now().millisecondsSinceEpoch}'
            : item.id;
        cached.add(CartItem(
          id: id,
          productId: item.productId,
          name: item.name,
          imageUrl: item.imageUrl,
          price: item.price,
          size: item.size,
          color: item.color,
          quantity: item.quantity,
          timestamp: item.timestamp,
        ));
      }
      await _storageService.saveJsonList(
        cacheKey,
        cached.map((e) => e.toMap()).toList(),
      );
      return true;
    } catch (e) {
      AppLogger.error('Error adding to cart', e);
      return false;
    }
  }

  Future<bool> removeFromCart(String userId, String cartItemId) async {
    try {
      final cacheKey = _getCartCacheKey(userId);
      final cached = await getCachedCart(userId);
      cached.removeWhere((e) => e.id == cartItemId);
      await _storageService.saveJsonList(
        cacheKey,
        cached.map((e) => e.toMap()).toList(),
      );
      return true;
    } catch (e) {
      AppLogger.error('Error removing from cart', e);
      return false;
    }
  }

  Future<bool> updateQuantity(
    String userId,
    String cartItemId,
    int newQuantity,
  ) async {
    try {
      if (newQuantity <= 0) {
        return await removeFromCart(userId, cartItemId);
      }
      final cacheKey = _getCartCacheKey(userId);
      final cached = await getCachedCart(userId);
      final idx = cached.indexWhere((e) => e.id == cartItemId);
      if (idx < 0) return false;
      cached[idx] = cached[idx].copyWith(quantity: newQuantity);
      await _storageService.saveJsonList(
        cacheKey,
        cached.map((e) => e.toMap()).toList(),
      );
      return true;
    } catch (e) {
      AppLogger.error('Error updating quantity', e);
      return false;
    }
  }

  Future<bool> clearCart(String userId) async {
    try {
      await _storageService.saveJsonList(_getCartCacheKey(userId), []);
      return true;
    } catch (e) {
      AppLogger.error('Error clearing cart', e);
      return false;
    }
  }

  Stream<List<CartItem>> getCartStream(String userId) {
    return Stream.fromFuture(getCart(userId));
  }

  Future<List<CartItem>> getCart(String userId) async {
    try {
      return await getCachedCart(userId);
    } catch (e) {
      AppLogger.error('Error getting cart', e);
      return [];
    }
  }

  Future<List<CartItem>> getCachedCart(String userId) async {
    try {
      final cacheKey = _getCartCacheKey(userId);
      final cachedData = await _storageService.readJsonList(cacheKey);
      if (cachedData == null) return [];
      return cachedData.map((map) => CartItem.fromMap(map)).toList();
    } catch (e) {
      AppLogger.error('Error getting cached cart', e);
      return [];
    }
  }

  Future<int> getCartItemCount(String userId) async {
    try {
      final cart = await getCart(userId);
      return cart.fold<int>(0, (sum, item) => sum + item.quantity);
    } catch (e) {
      AppLogger.error('Error getting cart count', e);
      return 0;
    }
  }

  Future<void> syncCartToFirestore(String userId) async {}
}
