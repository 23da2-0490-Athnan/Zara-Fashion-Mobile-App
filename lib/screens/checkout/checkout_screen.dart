import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/cart.dart';
import '../../models/user.dart';
import '../../providers/app_provider.dart';
import '../../utils/theme.dart';
import '../profile/address_screen.dart';
import '../profile/add_card_screen.dart';
import 'payment_success_screen.dart';

const String _kCashOnDelivery = 'Cash on Delivery';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPaymentMethod = _kCashOnDelivery;
  String? _selectedCardId;
  String? _selectedAddressId;
  bool _initialized = false;

  void _showAlert(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUserData());
  }

  Future<void> _loadUserData() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    await provider.refreshUserProfile();
    if (!mounted) return;
    _applyDefaultsFromUser(provider.authService.currentUser);
    setState(() => _initialized = true);
  }

  void _applyDefaultsFromUser(User? user) {
    final addresses = user?.addresses ?? [];
    final cards = user?.paymentCards ?? [];

    if (addresses.isNotEmpty) {
      _selectedAddressId = addresses
          .firstWhere((a) => a.isDefault, orElse: () => addresses.first)
          .id;
    } else {
      _selectedAddressId = null;
    }

    if (cards.isNotEmpty) {
      final defaultCard = cards.firstWhere(
        (c) => c.isDefault,
        orElse: () => cards.first,
      );
      _selectedCardId = defaultCard.id;
      _selectedPaymentMethod =
          '${defaultCard.cardType} •••• ${defaultCard.lastFourDigits}';
    } else {
      _selectedCardId = null;
      _selectedPaymentMethod = _kCashOnDelivery;
    }
  }

  bool get _hasValidPayment {
    if (_selectedPaymentMethod == _kCashOnDelivery) return true;
    return _selectedCardId != null;
  }

  Future<void> _placeOrder() async {
    final provider = Provider.of<AppProvider>(context, listen: false);

    if (!provider.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to place an order')),
      );
      return;
    }

    if (_selectedAddressId == null) {
      _showAlert(
        'Address required',
        'Please add or select a delivery address before checkout.',
      );
      return;
    }

    if (!_hasValidPayment) {
      _showAlert(
        'Payment required',
        'Please select Cash on Delivery or a saved card.',
      );
      return;
    }

    final address = provider.authService.currentUser!.addresses.firstWhere(
      (a) => a.id == _selectedAddressId,
    );

    final order = await provider.placeOrder(
      paymentMethod: _selectedPaymentMethod,
      shippingAddress: address.fullAddress,
    );

    if (!mounted) return;

    if (order != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Order placed successfully!'),
          backgroundColor: AppColors.successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PaymentSuccessScreen(order: order),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to place order. Please try again.'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final cartItems = provider.cartService.cartItems;
    final user = provider.authService.currentUser;

    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (cartItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Review')),
        body: const Center(child: Text('Your cart is empty')),
      );
    }

    final canCheckout =
        _selectedAddressId != null && _hasValidPayment;

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        title: Text('Order Review', style: AppTextStyles.heading2()),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Items (${cartItems.length})',
                    style: AppTextStyles.subtitle(color: AppColors.textDark),
                  ),
                  const SizedBox(height: 12),
                  ...cartItems.map((item) => _OrderItemCard(item: item)),

                  const SizedBox(height: 24),
                  _PriceRow(
                    label: 'Subtotal',
                    value:
                        'LKR ${provider.cartService.subtotal.toStringAsFixed(2)}',
                  ),
                  _PriceRow(
                    label: 'Shipping',
                    value:
                        'LKR ${provider.cartService.shippingFee.toStringAsFixed(2)}',
                  ),
                  _PriceRow(
                    label: 'Tax',
                    value:
                        'LKR ${provider.cartService.taxFee.toStringAsFixed(2)}',
                  ),
                  const Divider(height: 24),
                  _PriceRow(
                    label: 'Total',
                    value:
                        'LKR ${provider.cartService.total.toStringAsFixed(2)}',
                    isTotal: true,
                  ),

                  const SizedBox(height: 28),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Payment',
                        style: AppTextStyles.subtitle(color: AppColors.textDark),
                      ),
                      TextButton(
                        onPressed: () => _showPaymentMethodSheet(context),
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _PaymentMethodCard(
                    icon: _selectedCardId != null
                        ? Icons.credit_card
                        : Icons.payments_outlined,
                    name: _selectedPaymentMethod,
                  ),
                  if (!_hasValidPayment) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Select a payment method',
                      style: AppTextStyles.caption(color: AppColors.errorRed),
                    ),
                  ],

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Delivery address',
                        style: AppTextStyles.subtitle(color: AppColors.textDark),
                      ),
                      TextButton(
                        onPressed: () => _showAddressSheet(context),
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_selectedAddressId != null && user != null)
                    _AddressCard(
                      address: user.addresses.firstWhere(
                        (a) => a.id == _selectedAddressId,
                      ),
                    )
                  else
                    _EmptySelectionCard(
                      message: 'No address selected',
                      actionLabel: 'Add address',
                      onAction: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddressScreen(),
                          ),
                        );
                        await _loadUserData();
                      },
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: canCheckout ? _placeOrder : null,
                  child: Text(
                    'Place order · LKR ${provider.cartService.total.toStringAsFixed(2)}',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentMethodSheet(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final savedCards = provider.authService.currentUser?.paymentCards ?? [];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment method',
                style: AppTextStyles.heading2(color: AppColors.textDark),
              ),
              const SizedBox(height: 16),
              _PaymentOption(
                icon: Icons.payments_outlined,
                name: _kCashOnDelivery,
                isSelected: _selectedPaymentMethod == _kCashOnDelivery,
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = _kCashOnDelivery;
                    _selectedCardId = null;
                  });
                  Navigator.pop(sheetContext);
                },
              ),
              if (savedCards.isNotEmpty) ...[
                const Divider(height: 24),
                Text(
                  'Saved cards',
                  style: AppTextStyles.caption(color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                ...savedCards.map((card) {
                  final displayName =
                      '${card.cardType} •••• ${card.lastFourDigits}';
                  return _PaymentOption(
                    icon: Icons.credit_card,
                    name: displayName,
                    subtitle: card.cardHolderName,
                    isSelected: _selectedCardId == card.id,
                    onTap: () {
                      setState(() {
                        _selectedPaymentMethod = displayName;
                        _selectedCardId = card.id;
                      });
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
              const Divider(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, color: AppColors.primary),
                ),
                title: Text(
                  'Add new card',
                  style: AppTextStyles.body(color: AppColors.primary).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddCardScreen()),
                  );
                  await _loadUserData();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddressSheet(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final addresses = provider.authService.currentUser?.addresses ?? [];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select address',
                style: AppTextStyles.heading2(color: AppColors.textDark),
              ),
              const SizedBox(height: 16),
              if (addresses.isEmpty)
                Text(
                  'No saved addresses yet.',
                  style: AppTextStyles.body(color: AppColors.textMuted),
                )
              else
                ...addresses.map((address) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(address.name),
                    subtitle: Text(address.fullAddress),
                    trailing: _selectedAddressId == address.id
                        ? const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      setState(() => _selectedAddressId = address.id);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddressScreen(),
                      ),
                    );
                    await _loadUserData();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add new address'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptySelectionCard extends StatelessWidget {
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _EmptySelectionCard({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(message, style: AppTextStyles.body()),
          ),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _OrderItemCard extends StatelessWidget {
  final CartItem item;

  const _OrderItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final imagePath = item.product.images.isNotEmpty
        ? item.product.images.first
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imagePath.isEmpty
                  ? const Icon(Icons.shopping_bag, color: AppColors.textMuted)
                  : imagePath.startsWith('http')
                      ? Image.network(
                          imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        )
                      : Image.asset(
                          imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: AppTextStyles.body(color: AppColors.textDark).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Qty ${item.quantity}',
                  style: AppTextStyles.caption(),
                ),
              ],
            ),
          ),
          Text(
            'LKR ${item.totalPrice.toStringAsFixed(0)}',
            style: AppTextStyles.body(color: AppColors.textDark).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _PriceRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? AppTextStyles.subtitle(color: AppColors.textDark)
                : AppTextStyles.body(color: AppColors.textMuted),
          ),
          Text(
            value,
            style: isTotal
                ? AppTextStyles.heading2(color: AppColors.primary)
                    .copyWith(fontSize: 18)
                : AppTextStyles.body(color: AppColors.textDark).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final IconData icon;
  final String name;

  const _PaymentMethodCard({required this.icon, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: AppTextStyles.body(color: AppColors.textDark).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String name;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.icon,
    required this.name,
    this.subtitle,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isSelected ? AppColors.primary : AppColors.textMuted,
      ),
      title: Text(
        name,
        style: AppTextStyles.body(color: AppColors.textDark).copyWith(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTextStyles.caption())
          : null,
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: AppColors.primary)
          : null,
      onTap: onTap,
    );
  }
}

class _AddressCard extends StatelessWidget {
  final Address address;

  const _AddressCard({required this.address});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceBlue,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                address.name,
                style: AppTextStyles.body(color: AppColors.textDark).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (address.isDefault) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(address.phoneNumber, style: AppTextStyles.caption()),
          const SizedBox(height: 4),
          Text(address.fullAddress, style: AppTextStyles.caption()),
        ],
      ),
    );
  }
}
