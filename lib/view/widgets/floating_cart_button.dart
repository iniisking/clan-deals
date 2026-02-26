// ignore_for_file: deprecated_member_use

import 'package:clan_test/controller/cart_controller.dart';
import 'package:clan_test/view/constants/colors.dart';
import 'package:clan_test/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class FloatingCartButton extends StatelessWidget {
  const FloatingCartButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Consumer<CartController>(
      builder: (context, cartController, _) {
        final count = cartController.totalItems;
        return GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 20.spMin,
              vertical: 16.spMin,
            ),
            decoration: BoxDecoration(
              color: primary200,
              borderRadius: BorderRadius.circular(100.spMin),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 8.spMin,
                  offset: Offset(0, 2.spMin),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Assets.images.shoppingBag.image(
                  height: 28.spMin,
                  width: 28.spMin,
                  color: white100,
                ),
                if (count > 0) ...[
                  SizedBox(width: 8.spMin),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.spMin,
                      vertical: 4.spMin,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100.spMin),
                    ),
                    child: Text(
                      count > 99 ? '99+' : count.toString(),
                      style: TextStyle(
                        fontSize: 14.spMin,
                        fontWeight: FontWeight.bold,
                        color: primary200,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
