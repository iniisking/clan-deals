// ignore_for_file: prefer_final_fields
import 'package:clan_test/model/cart_item.dart';
import 'package:clan_test/services/auth_service.dart';
import 'package:clan_test/services/cart_service.dart';
import 'package:clan_test/utils/logger.dart';
import 'package:flutter/foundation.dart';

class CartController extends ChangeNotifier {
  CartController({
    required CartService cartService,
    required AuthService authService,
  })  : _cartService = cartService,
        _authService = authService;

  final CartService _cartService;
  final AuthService _authService;

  List<CartItem> _cartItems = [];
  bool _isLoading = false;
  bool _isSyncing = false;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;

  // Calculated properties
  int get totalItems => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal =>
      _cartItems.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  double get tax => subtotal * 0.0; // 0% tax for now
  double get shippingCost => 8.00;
  double get total => subtotal + shippingCost + tax;

  /// Load cart from cache (SharedPreferences). Works for guest via effective UID.
  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();

    try {
      final uid = await _authService.getEffectiveUid();
      _cartItems = await _cartService.getCart(uid);
    } catch (e) {
      AppLogger.error('Error loading cart', e);
      _cartItems = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Listen to cart changes (poll from cache). Works for guest via effective UID.
  Future<void> startListening() async {
    final uid = await _authService.getEffectiveUid();
    _cartService.getCartStream(uid).listen(
      (items) {
        _cartItems = items;
        notifyListeners();
      },
      onError: (e) {
        AppLogger.error('Error listening to cart', e);
      },
    );
  }

  /// Add item to cart. Works for guest via effective UID (SharedPreferences).
  Future<bool> addToCart({
    required String productId,
    required String name,
    required String imageUrl,
    required double price,
    required String size,
    required String color,
    required int quantity,
  }) async {
    final uid = await _authService.getEffectiveUid();
    final item = CartItem(
      id: '',
      productId: productId,
      name: name,
      imageUrl: imageUrl,
      price: price,
      size: size,
      color: color,
      quantity: quantity,
      timestamp: DateTime.now(),
    );

    try {
      final success = await _cartService.addToCart(uid, item);
      if (success) await loadCart();
      return success;
    } catch (e) {
      AppLogger.error('Error adding to cart', e);
      return false;
    }
  }

  /// Remove item from cart
  Future<bool> removeItem(String cartItemId) async {
    final uid = await _authService.getEffectiveUid();
    try {
      final success = await _cartService.removeFromCart(uid, cartItemId);
      if (success) {
        _cartItems.removeWhere((item) => item.id == cartItemId);
        notifyListeners();
        await loadCart();
      }
      return success;
    } catch (e) {
      AppLogger.error('Error removing item', e);
      return false;
    }
  }

  /// Update item quantity
  Future<bool> updateQuantity(String cartItemId, int newQuantity) async {
    final uid = await _authService.getEffectiveUid();
    try {
      final success = await _cartService.updateQuantity(
        uid,
        cartItemId,
        newQuantity,
      );
      if (success) {
        // Optimistically update local state
        final index = _cartItems.indexWhere((item) => item.id == cartItemId);
        if (index != -1) {
          if (newQuantity <= 0) {
            _cartItems.removeAt(index);
          } else {
            _cartItems[index] = _cartItems[index].copyWith(
              quantity: newQuantity,
            );
          }
          notifyListeners();
        }
        // Reload to sync
        await loadCart();
      }
      return success;
    } catch (e) {
      AppLogger.error('Error updating quantity', e);
      return false;
    }
  }

  /// Clear entire cart
  Future<bool> clearCart() async {
    final uid = await _authService.getEffectiveUid();
    try {
      final success = await _cartService.clearCart(uid);
      if (success) {
        _cartItems = [];
        notifyListeners();
      }
      return success;
    } catch (e) {
      AppLogger.error('Error clearing cart', e);
      return false;
    }
  }

  /// Get cart item count (for badge)
  Future<int> getCartItemCount() async {
    final uid = await _authService.getEffectiveUid();
    try {
      return await _cartService.getCartItemCount(uid);
    } catch (e) {
      AppLogger.error('Error getting cart count', e);
      return totalItems;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
