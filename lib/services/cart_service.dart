import 'package:flutter/foundation.dart';
import '../models/cart.dart';
import '../models/product.dart';
import 'auth_service.dart';

class CartService {
  final AuthService authService;

  CartService({required this.authService});

  List<CartItem> get cartItems => authService.currentUser?.cart ?? [];
  int get itemCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal {
    return cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  }

  double get shippingFee => subtotal > 0 ? 32.0 : 0.0;
  double get taxFee => subtotal > 0 ? 9.0 : 0.0;
  double get total => subtotal + shippingFee + taxFee;

  Future<void> init() async {}

  Future<bool> addItem({
    required Product product,
    int quantity = 1,
    String? selectedColor,
    String? selectedStorage,
  }) async {
    try {
      await authService.refreshCurrentUser();
      var user = authService.currentUser;
      if (user == null) {
        debugPrint('Add to cart: no logged-in user profile');
        return false;
      }

      final items = List<CartItem>.from(user.cart);
      final existingIndex = items.indexWhere(
        (item) =>
            item.product.id == product.id &&
            item.selectedColor == selectedColor &&
            item.selectedStorage == selectedStorage,
      );

      if (existingIndex != -1) {
        items[existingIndex] = items[existingIndex].copyWith(
          quantity: items[existingIndex].quantity + quantity,
        );
      } else {
        items.add(
          CartItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            product: product,
            quantity: quantity,
            selectedColor: selectedColor,
            selectedStorage: selectedStorage,
          ),
        );
      }

      await authService.updateUser(user.copyWith(cart: items));
      return true;
    } catch (e, st) {
      debugPrint('Add to cart error: $e\n$st');
      return false;
    }
  }

  Future<void> updateQuantity(String itemId, int newQuantity) async {
    await authService.refreshCurrentUser();
    final user = authService.currentUser;
    if (user == null) return;

    if (newQuantity <= 0) {
      await removeItem(itemId);
      return;
    }

    final items = List<CartItem>.from(user.cart);
    final index = items.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      items[index] = items[index].copyWith(quantity: newQuantity);
      await authService.updateUser(user.copyWith(cart: items));
    }
  }

  Future<void> removeItem(String itemId) async {
    final user = authService.currentUser;
    if (user == null) return;

    final items = List<CartItem>.from(user.cart);
    items.removeWhere((item) => item.id == itemId);
    await authService.updateUser(user.copyWith(cart: items));
  }

  Future<void> removeItems(List<String> itemIds) async {
    final user = authService.currentUser;
    if (user == null) return;

    final items = List<CartItem>.from(user.cart);
    items.removeWhere((item) => itemIds.contains(item.id));
    await authService.updateUser(user.copyWith(cart: items));
  }

  Future<void> clearCart() async {
    final user = authService.currentUser;
    if (user == null) return;
    await authService.updateUser(user.copyWith(cart: []));
  }

  bool isInCart(String productId) {
    return cartItems.any((item) => item.product.id == productId);
  }

  int getItemQuantity(String productId) {
    for (final item in cartItems) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }
}
