import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../models/product.dart';
import '../providers/app_provider.dart';
import 'rating_row.dart';
import '../utils/ui_helpers.dart';

class ProductCardWidget extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onWishlistTap;
  final bool compact;
  final String? heroTag;

  const ProductCardWidget({
    super.key,
    required this.product,
    this.onTap,
    this.onWishlistTap,
    this.compact = false,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isInWishlist = provider.isInWishlist(product.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: compact ? 160 : null,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: AppColors.textDark.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Full image
            Positioned.fill(
              child: _buildProductImage(product.mainImage),
            ),

            // Gradient Overlay
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      AppColors.textDark.withValues(alpha: 0.7),
                      AppColors.textDark.withValues(alpha: 0.9),
                    ],
                    stops: const [0.0, 0.4, 0.8, 1.0],
                  ),
                ),
              ),
            ),

            // Content
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (product.rating > 0) ...[
                    RatingRow(rating: product.rating, textColor: AppColors.white),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    product.name,
                    style: AppTextStyles.body(color: AppColors.white).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: _buildPriceRowOverlay()),
                      Material(
                        color: AppColors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          onTap: () {
                             provider.addToCart(product: product, quantity: 1);
                             showAddedToCartNotice(context, productName: product.name);
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.add_shopping_cart_rounded,
                              color: AppColors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Badges
            if (product.isFeatured || product.hasDiscount)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    product.hasDiscount ? 'SALE' : 'NEW',
                    style: AppTextStyles.caption(color: AppColors.white),
                  ),
                ),
              ),

            // Wishlist
            Positioned(
              top: 4,
              right: 4,
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  icon: Icon(
                    isInWishlist
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isInWishlist ? AppColors.errorRed : AppColors.white,
                    size: 22,
                  ),
                  onPressed: () => provider.toggleWishlist(product),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRowOverlay() {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(
          'LKR ${product.effectivePrice.toInt()}',
          style: AppTextStyles.subtitle(color: AppColors.white),
        ),
        if (product.hasDiscount)
          Text(
            'LKR ${product.price.toInt()}',
            style: AppTextStyles.caption(color: AppColors.white.withValues(alpha: 0.7)).copyWith(
              decoration: TextDecoration.lineThrough,
              decorationColor: AppColors.white.withValues(alpha: 0.7),
            ),
          ),
      ],
    );
  }

  Widget _buildProductImage(String imagePath) {
    return ColoredBox(
      color: AppColors.surfaceGrey,
      child: imagePath.isEmpty
          ? const Center(
              child: Icon(Icons.image_not_supported, color: AppColors.textMuted),
            )
          : imagePath.startsWith('http')
              ? CachedNetworkImage(
                  imageUrl: imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  placeholder: (_, __) =>
                      const ColoredBox(color: AppColors.surfaceGrey),
                  errorWidget: (_, __, ___) => const Icon(
                    Icons.image_not_supported,
                    color: AppColors.textMuted,
                  ),
                )
              : Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.image_not_supported,
                    color: AppColors.textMuted,
                  ),
                ),
    );
  }
}
