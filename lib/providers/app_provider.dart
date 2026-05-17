import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';
import '../services/database_service.dart';
import '../services/wishlist_service.dart';
import '../services/backend_bootstrap_service.dart';

class AppProvider with ChangeNotifier {
  final AuthService authService = AuthService();
  final DatabaseService databaseService = DatabaseService();
  late final CartService cartService;
  late final OrderService orderService;
  late final WishlistService wishlistService;

  AppProvider() {
    cartService = CartService(authService: authService);
    orderService = OrderService(databaseService: databaseService);
    wishlistService = WishlistService(authService: authService);
  }

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;
  String? _initializationError;
  String? get initializationError => _initializationError;

  List<Category> _categories = [];
  List<Brand> _brands = [];

  List<Category> get categories => _categories;
  List<Brand> get brands => _brands;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _initializationError = null;
      // Add a timeout to the entire initialization process
      await Future.any([
        _runInitialization(),
        Future.delayed(const Duration(seconds: 15)).then((_) {
          throw Exception(
            'Initialization timed out. Please check your internet connection.',
          );
        }),
      ]);
    } catch (e) {
      _initializationError = e.toString();
      debugPrint('Initialization error: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _runInitialization() async {
    await databaseService.init();
    await BackendBootstrapService(databaseService: databaseService).run();
    await authService.init();
    await cartService.init();
    await wishlistService.init();

    // Fetch initial data from Firestore
    _categories = (await databaseService.getCategories()).cast<Category>();
    _brands = (await databaseService.getBrands()).cast<Brand>();
  }

  // --- Auth related ---
  bool get isLoggedIn => authService.isLoggedIn;
  bool get isAdmin => authService.currentUser?.role == 'admin';

  Future<String?> signIn(String email, String password) async {
    final result = await authService.signIn(email, password);
    if (result == null) {
      await _onAuthSuccess();
    }
    notifyListeners();
    return result;
  }

  Future<String?> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final result = await authService.signUp(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    );
    if (result == null) {
      await _onAuthSuccess();
    }
    notifyListeners();
    return result;
  }

  /// Google sign-in and sign-up (creates Firestore profile if missing).
  Future<String?> signInWithGoogle() async {
    final result = await authService.signInWithGoogle();
    if (result == null) {
      await _onAuthSuccess();
      notifyListeners();
      return null;
    }
    if (result == 'Google sign-in cancelled') {
      return result;
    }
    debugPrint('Google sign-in failed: $result');
    return result;
  }

  Future<void> _onAuthSuccess() async {
    await refreshUserProfile();
    try {
      if (_categories.isEmpty) {
        _categories = (await databaseService.getCategories()).cast<Category>();
      }
      if (_brands.isEmpty) {
        _brands = (await databaseService.getBrands()).cast<Brand>();
      }
    } catch (e) {
      debugPrint('Reload catalog after auth: $e');
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await authService.logout();
    await cartService.clearCart();
    notifyListeners();
  }

  // Cart related
  Future<bool> addToCart({
    required Product product,
    int quantity = 1,
    String? selectedColor,
    String? selectedStorage,
  }) async {
    if (!isLoggedIn) {
      await authService.refreshCurrentUser();
    }
    if (authService.currentUser == null) return false;

    final success = await cartService.addItem(
      product: product,
      quantity: quantity,
      selectedColor: selectedColor,
      selectedStorage: selectedStorage,
    );
    notifyListeners();
    return success;
  }

  Future<void> updateCartQuantity(String itemId, int quantity) async {
    await cartService.updateQuantity(itemId, quantity);
    notifyListeners();
  }

  Future<void> removeFromCart(String itemId) async {
    await cartService.removeItem(itemId);
    notifyListeners();
  }

  Future<void> removeSelectedCartItems(List<String> itemIds) async {
    await cartService.removeItems(itemIds);
    notifyListeners();
  }

  // Wishlist related
  Future<bool> toggleWishlist(Product product) async {
    if (!isLoggedIn) {
      await authService.refreshCurrentUser();
    }
    if (authService.currentUser == null) return false;

    final ok = await wishlistService.toggleWishlist(product);
    notifyListeners();
    return ok;
  }

  bool isInWishlist(String productId) {
    return wishlistService.isInWishlist(productId);
  }

  // Order related
  Future<Order?> placeOrder({
    required String paymentMethod,
    required String shippingAddress,
  }) async {
    if (authService.currentUser == null) return null;
    if (cartService.cartItems.isEmpty) return null;

    try {
      final order = await orderService.placeOrder(
        userId: authService.currentUser!.id,
        items: List<CartItem>.from(cartService.cartItems),
        subtotal: cartService.subtotal,
        shippingFee: cartService.shippingFee,
        taxFee: cartService.taxFee,
        paymentMethod: paymentMethod,
        shippingAddress: shippingAddress,
      );

      await cartService.clearCart();
      notifyListeners();
      return order;
    } catch (e) {
      debugPrint('Place order error: $e');
      return null;
    }
  }

  // Public method so UI widgets can trigger a rebuild after
  // direct authService mutations (e.g. add/edit/delete address).
  void refresh() => notifyListeners();

  /// Fetch latest user document from Firestore and refresh cart/wishlist state.
  Future<void> refreshUserProfile() async {
    await authService.refreshCurrentUser();
    await cartService.init();
    await wishlistService.init();
    notifyListeners();
  }
}
