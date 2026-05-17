import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/cart.dart';
import '../../providers/app_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/gold_button.dart';
import '../../widgets/order_summary_card.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final Set<String> _selectedItems = {};
  bool _isSelectionMode = false;

  void _toggleSelection(String itemId) {
    setState(() {
      if (_selectedItems.contains(itemId)) {
        _selectedItems.remove(itemId);
      } else {
        _selectedItems.add(itemId);
      }
      _isSelectionMode = _selectedItems.isNotEmpty;
    });
  }

  void _selectAll(List<CartItem> items) {
    setState(() {
      if (_selectedItems.length == items.length) {
        _selectedItems.clear();
        _isSelectionMode = false;
      } else {
        _selectedItems.clear();
        for (var item in items) {
          _selectedItems.add(item.id);
        }
        _isSelectionMode = true;
      }
    });
  }

  Future<void> _removeSelected() async {
    final provider = Provider.of<AppProvider>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Items'),
        content: Text(
          'Are you sure you want to remove ${_selectedItems.length} items?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await provider.removeSelectedCartItems(_selectedItems.toList());
      setState(() {
        _selectedItems.clear();
        _isSelectionMode = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final cartItems = provider.cartService.cartItems;

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        title: Text(
          _isSelectionMode
              ? '${_selectedItems.length} Selected'
              : 'My Cart (${cartItems.length})',
          style: AppTextStyles.heading2(),
        ),
        leading: IconButton(
          icon: Icon(_isSelectionMode ? Icons.close : Icons.arrow_back),
          onPressed: () {
            if (_isSelectionMode) {
              setState(() {
                _selectedItems.clear();
                _isSelectionMode = false;
              });
            } else {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          if (cartItems.isNotEmpty)
            Checkbox(
              value:
                  cartItems.isNotEmpty &&
                  _selectedItems.length == cartItems.length,
              activeColor: AppTheme.primaryColor,
              onChanged: (_) => _selectAll(cartItems),
            ),
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: AppTheme.errorColor,
              ),
              onPressed: _removeSelected,
            ),
        ],
      ),
      body: cartItems.isEmpty
          ? _EmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return _CartItemCard(
                        cartItem: item,
                        isSelected: _selectedItems.contains(item.id),
                        onSelect: () => _toggleSelection(item.id),
                      );
                    },
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: BoxDecoration(
                    color: AppColors.scaffold,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textDark.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        OrderSummaryCard(
                          subtotal: provider.cartService.subtotal,
                          delivery: 0,
                          discount: 0,
                          total: provider.cartService.total,
                        ),
                        const SizedBox(height: 16),
                        GoldButton(
                          label: 'Proceed to Checkout',
                          onPressed: _isSelectionMode
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const CheckoutScreen(),
                                    ),
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: AppColors.textMuted.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text('Your cart is empty', style: AppTextStyles.heading2()),
            const SizedBox(height: 8),
            Text(
              'Add items to get started',
              style: AppTextStyles.body(),
            ),
            const SizedBox(height: 24),
            GoldButton(
              label: 'Start Shopping',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem cartItem;
  final bool isSelected;
  final VoidCallback onSelect;

  const _CartItemCard({
    required this.cartItem,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primaryColor.withValues(alpha: 0.05)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
        ),
      ),
      child: Row(
        children: [
          // Checkbox
          Checkbox(
            value: isSelected,
            activeColor: AppTheme.primaryColor,
            onChanged: (_) => onSelect(),
          ),

          // Product image
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: cartItem.product.images.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: (cartItem.product.images.first.startsWith('http'))
                        ? Image.network(
                            cartItem.product.images.first,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            cartItem.product.images.first,
                            fit: BoxFit.cover,
                          ),
                  )
                : Icon(Icons.shopping_bag, size: 30, color: Colors.grey[400]),
          ),

          const SizedBox(width: 12),

          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cartItem.product.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        cartItem.product.brand,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.verified,
                      size: 10,
                      color: AppTheme.primaryColor,
                    ),
                  ],
                ),
                if (cartItem.selectedColor != null ||
                    cartItem.selectedStorage != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (cartItem.selectedColor != null)
                        '${cartItem.selectedColor}',
                      if (cartItem.selectedStorage != null)
                        '${cartItem.selectedStorage}',
                    ].join(' | '),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'LKR ${cartItem.product.effectivePrice.toInt()}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Delete button
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: AppTheme.errorColor,
                      ),
                      onPressed: () {
                        provider.removeFromCart(cartItem.id);
                      },
                    ),
                  ],
                ),
                // Quantity controls - below price row
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.borderColor),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, size: 14),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        onPressed: () {
                          if (cartItem.quantity > 1) {
                            provider.updateCartQuantity(
                              cartItem.id,
                              cartItem.quantity - 1,
                            );
                          } else {
                            provider.removeFromCart(cartItem.id);
                          }
                        },
                      ),
                      Text(
                        '${cartItem.quantity}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, size: 14),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        onPressed: () {
                          if (cartItem.quantity < cartItem.product.stock) {
                            provider.updateCartQuantity(
                              cartItem.id,
                              cartItem.quantity + 1,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
