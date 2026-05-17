import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/app_provider.dart';
import '../../widgets/gold_button.dart';
import '../../widgets/product_card_widget.dart';
import '../product/product_detail_screen.dart';
import '../store/store_screen.dart';

class WishlistScreen extends StatelessWidget {
  final VoidCallback? onBrowse;

  const WishlistScreen({super.key, this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final wishlistItems = provider.wishlistService.wishlistItems;

    void browseProducts() {
      if (onBrowse != null) {
        onBrowse!();
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const StoreScreen()),
        );
      }
    }

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        title: Text('Favorites', style: AppTextStyles.heading2()),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
            tooltip: 'Browse products',
            onPressed: browseProducts,
          ),
        ],
      ),
      body: wishlistItems.isEmpty
          ? _EmptyWishlist(onBrowse: browseProducts)
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.58,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: wishlistItems.length,
              itemBuilder: (context, index) {
                final product = wishlistItems[index];
                return ProductCardWidget(
                  product: product,
                  heroTag: 'wishlist_${product.id}',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: product),
                      ),
                    );
                  },
                  onWishlistTap: () => provider.toggleWishlist(product),
                );
              },
            ),
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  final VoidCallback onBrowse;

  const _EmptyWishlist({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border_rounded,
              size: 80,
              color: AppColors.textMuted.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text('Your wishlist is empty', style: AppTextStyles.heading2()),
            const SizedBox(height: 8),
            Text(
              'Add items you love to your wishlist',
              style: AppTextStyles.body(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GoldButton(
              label: 'Explore Products',
              onPressed: onBrowse,
            ),
          ],
        ),
      ),
    );
  }
}
