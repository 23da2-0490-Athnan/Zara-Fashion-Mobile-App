import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../screens/cart/cart_screen.dart';

void showAddedToCartNotice(
  BuildContext context, {
  required String productName,
}) {
  final top = MediaQuery.of(context).padding.top + 8;

  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.white, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$productName added to cart',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(top: top, left: 16, right: 16),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'VIEW CART',
          textColor: AppColors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
        ),
      ),
    );
}
