import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class RatingRow extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final bool showWriteReview;
  final VoidCallback? onWriteReview;

  final Color? textColor;

  const RatingRow({
    super.key,
    required this.rating,
    this.reviewCount = 0,
    this.showWriteReview = false,
    this.onWriteReview,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RatingBarIndicator(
          rating: rating,
          itemBuilder: (_, __) => const Icon(
            Icons.star_rounded,
            color: AppColors.starYellow,
          ),
          itemCount: 5,
          itemSize: 16,
        ),
        const SizedBox(width: 6),
        Text(
          rating.toStringAsFixed(1),
          style: AppTextStyles.subtitle(color: textColor ?? AppColors.textDark),
        ),
        if (reviewCount > 0) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewCount reviews)',
            style: AppTextStyles.caption(),
          ),
        ],
        if (showWriteReview) ...[
          const Spacer(),
          TextButton(
            onPressed: onWriteReview,
            child: Text(
              'Write Review',
              style: AppTextStyles.caption(color: AppColors.primary),
            ),
          ),
        ],
      ],
    );
  }
}
