import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class OrderSummaryCard extends StatelessWidget {
  final double subtotal;
  final double delivery;
  final double discount;
  final double total;

  const OrderSummaryCard({
    super.key,
    required this.subtotal,
    required this.delivery,
    required this.discount,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceGrey,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _row('Subtotal', subtotal),
          _row('Delivery', delivery, isFree: delivery == 0),
          if (discount > 0)
            _row('Discount', -discount, isDiscount: true),
          const Divider(color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppTextStyles.subtitle(color: AppColors.textDark)),
              Text(
                'LKR ${total.toStringAsFixed(2)}',
                style: AppTextStyles.heading2(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double value, {bool isFree = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body()),
          Text(
            isFree ? 'FREE' : 'LKR ${value.abs().toStringAsFixed(2)}',
            style: AppTextStyles.subtitle(
              color: isDiscount ? AppColors.errorRed : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
