import 'package:flutter/foundation.dart';
import '../models/product.dart';
import 'auth_service.dart';

class WishlistService {
  final AuthService authService;

  WishlistService({required this.authService});

  List<Product> get wishlistItems => authService.currentUser?.wishlist ?? [];
  int get itemCount => wishlistItems.length;

  Future<void> init() async {}

  Future<bool> toggleWishlist(Product product) async {
    try {
      await authService.refreshCurrentUser();
      final user = authService.currentUser;
      if (user == null) {
        debugPrint('Wishlist: no user profile');
        return false;
      }

      final wishlist = List<Product>.from(wishlistItems);
      if (isInWishlist(product.id)) {
        wishlist.removeWhere((item) => item.id == product.id);
      } else {
        wishlist.add(product);
      }

      await authService.updateUser(
        user.copyWith(wishlist: wishlist),
      );
      return true;
    } catch (e, st) {
      debugPrint('Wishlist error: $e\n$st');
      return false;
    }
  }

  bool isInWishlist(String productId) {
    return wishlistItems.any((item) => item.id == productId);
  }

  Future<bool> removeFromWishlist(String productId) async {
    if (authService.currentUser == null) return false;
    final wishlist = List<Product>.from(wishlistItems);
    wishlist.removeWhere((item) => item.id == productId);
    await authService.updateUser(
      authService.currentUser!.copyWith(wishlist: wishlist),
    );
    return true;
  }

  Future<void> clearWishlist() async {
    if (authService.currentUser == null) return;
    await authService.updateUser(
      authService.currentUser!.copyWith(wishlist: []),
    );
  }
}
