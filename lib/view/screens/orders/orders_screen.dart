// ignore_for_file: unused_element, deprecated_member_use

import 'package:clan_test/view/constants/text.dart';
import 'package:clan_test/view/constants/theme_colors.dart';
import 'package:clan_test/view/constants/bottom_nav_screen.dart';
import 'package:clan_test/controller/theme_controller.dart';
import 'package:clan_test/controller/connectivity_controller.dart';
import 'package:clan_test/controller/cart_controller.dart';
import 'package:clan_test/model/cart_item.dart';
import 'package:clan_test/utils/price_format.dart';
import 'package:clan_test/view/widgets/toast_widget.dart';
import 'package:clan_test/view/widgets/state_widgets.dart';
import 'package:clan_test/view/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartController>().loadCart();
    });
  }

  Future<void> _updateQuantity(String cartItemId, int newQuantity) async {
    final cartController = context.read<CartController>();
    await cartController.updateQuantity(cartItemId, newQuantity);
  }

  Future<void> _removeItem(String cartItemId) async {
    final cartController = context.read<CartController>();
    final success = await cartController.removeItem(cartItemId);
    if (success) {
      toastInfo(msg: 'Item removed from cart');
    } else {
      toastError(msg: 'Failed to remove item');
    }
  }

  Future<void> _removeAll() async {
    final cartController = context.read<CartController>();
    final success = await cartController.clearCart();
    if (success) {
      toastInfo(msg: 'Cart cleared');
    } else {
      toastError(msg: 'Failed to clear cart');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<ThemeController, CartController, ConnectivityController>(
      builder: (context, themeController, cartController, connectivityController, child) {
        final themeColors = AppThemeColors(themeController.isDarkMode);
        final cartItems = cartController.cartItems;
        final isLoading = cartController.isLoading;
        final isOffline = !connectivityController.isConnected;

        return Scaffold(
          backgroundColor: themeColors.backgroundColor,
          appBar: AppBar(
            backgroundColor: themeColors.backgroundColor,
            elevation: 0,
            title: reusableText(
              'Cart',
              20.spMin,
              FontWeight.bold,
              themeColors.primaryTextColor,
              -0.41,
              TextAlign.center,
            ),
            centerTitle: true,
            actions: cartItems.isNotEmpty
                ? [
                    Padding(
                      padding: EdgeInsets.only(right: 16.spMin),
                      child: GestureDetector(
                        onTap: _removeAll,
                        child: Center(
                          child: reusableText(
                            'Remove All',
                            16.spMin,
                            FontWeight.w500,
                            themeColors.primaryTextColor,
                            -0.41,
                            TextAlign.right,
                          ),
                        ),
                      ),
                    ),
                  ]
                : null,
          ),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isOffline) const OfflineBanner(),
              Expanded(
                child: isLoading
                    ? Center(child: CircularProgressIndicator(color: primary200))
                    : cartItems.isEmpty
                        ? EmptyStateWidget(
                            title: 'Your Cart is Empty',
                            buttonLabel: 'Explore Products',
                            onAction: () {
                              final bottomNavState = context
                                  .findAncestorStateOfType<BottomNavScreenState>();
                              if (bottomNavState != null) {
                                bottomNavState.navigateToTab(0);
                              }
                            },
                          )
                        : _buildCartState(themeColors, cartController),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCartState(
    AppThemeColors themeColors,
    CartController cartController,
  ) {
    final subtotal = cartController.subtotal;
    final shippingCost = cartController.shippingCost;
    final tax = cartController.tax;
    final total = cartController.total;
    final cartItems = cartController.cartItems;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(
              horizontal: 24.spMin,
              vertical: 16.spMin,
            ),
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              final item = cartItems[index];
              return _buildCartItem(item, themeColors);
            },
          ),
        ),

        Container(
          padding: EdgeInsets.all(24.spMin),
          decoration: BoxDecoration(
            color: themeColors.backgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10.spMin,
                offset: Offset(0, -2.spMin),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildOrderSummaryRow(
                'Subtotal',
                '₦${formatPrice(subtotal)}',
                themeColors,
              ),
              SizedBox(height: 12.spMin),
              _buildOrderSummaryRow(
                'Shipping Cost',
                '₦${formatPrice(shippingCost)}',
                themeColors,
              ),
              SizedBox(height: 12.spMin),
              _buildOrderSummaryRow(
                'Tax',
                '₦${formatPrice(tax)}',
                themeColors,
              ),
              SizedBox(height: 16.spMin),
              Divider(color: themeColors.cardColor, thickness: 1.spMin),
              SizedBox(height: 16.spMin),
              _buildOrderSummaryRow(
                'Total',
                '₦${formatPrice(total)}',
                themeColors,
                isBold: true,
              ),
              SizedBox(height: 24.spMin),

              GestureDetector(
                onTap: () {
                  final count = cartController.totalItems;
                  toastInfo(
                    msg: 'Success! ${count == 1 ? '1 item' : '$count items'} in your cart.',
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 16.spMin),
                  decoration: BoxDecoration(
                    color: primary200,
                    borderRadius: BorderRadius.circular(8.spMin),
                  ),
                  child: Center(
                    child: reusableText(
                      'Checkout',
                      18.spMin,
                      FontWeight.bold,
                      themeColors.backgroundColor,
                      -0.41,
                      TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCartItem(CartItem item, AppThemeColors themeColors) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.spMin),
      padding: EdgeInsets.all(16.spMin),
      decoration: BoxDecoration(
        color: themeColors.cardColor,
        borderRadius: BorderRadius.circular(8.spMin),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.spMin),
            child: Image.network(
              item.imageUrl,
              width: 80.spMin,
              height: 80.spMin,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 80.spMin,
                  height: 80.spMin,
                  color: themeColors.cardColor,
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.grey[400],
                  ),
                );
              },
            ),
          ),
          SizedBox(width: 16.spMin),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                reusableText(
                  item.name,
                  16.spMin,
                  FontWeight.w500,
                  themeColors.primaryTextColor,
                  -0.41,
                  TextAlign.left,
                ),
                SizedBox(height: 4.spMin),
                // reusableText(
                //   'Size - ${item.size}',
                //   14.spMin,
                //   FontWeight.normal,
                //   themeColors.secondaryTextColor,
                //   -0.41,
                //   TextAlign.left,
                // ),
                // SizedBox(height: 2.spMin),
                // reusableText(
                //   'Color - ${item.color}',
                //   14.spMin,
                //   FontWeight.normal,
                //   themeColors.secondaryTextColor,
                //   -0.41,
                //   TextAlign.left,
                // ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              reusableText(
                '₦${formatPrice(item.price)}',
                16.spMin,
                FontWeight.bold,
                themeColors.primaryTextColor,
                -0.41,
                TextAlign.right,
              ),
              SizedBox(height: 8.spMin),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _updateQuantity(item.id, item.quantity - 1),
                    child: Container(
                      width: 32.spMin,
                      height: 32.spMin,
                      decoration: BoxDecoration(
                        color: primary200,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.remove,
                        color: themeColors.backgroundColor,
                        size: 18.spMin,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.spMin),
                  reusableText(
                    '${item.quantity}',
                    16.spMin,
                    FontWeight.normal,
                    themeColors.primaryTextColor,
                    -0.41,
                    TextAlign.center,
                  ),
                  SizedBox(width: 12.spMin),
                  GestureDetector(
                    onTap: () => _updateQuantity(item.id, item.quantity + 1),
                    child: Container(
                      width: 32.spMin,
                      height: 32.spMin,
                      decoration: BoxDecoration(
                        color: primary200,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add,
                        color: themeColors.backgroundColor,
                        size: 18.spMin,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryRow(
    String label,
    String value,
    AppThemeColors themeColors, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        reusableText(
          label,
          16.spMin,
          isBold ? FontWeight.bold : FontWeight.normal,
          themeColors.primaryTextColor,
          -0.41,
          TextAlign.left,
        ),
        reusableText(
          value,
          16.spMin,
          isBold ? FontWeight.bold : FontWeight.normal,
          themeColors.primaryTextColor,
          -0.41,
          TextAlign.right,
        ),
      ],
    );
  }
}
