import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'dart:io' show File;
import '../models/product.dart';
import '../models/cart.dart';
import '../models/user.dart';
import '../models/app_notification.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<void> init() async {
    try {
      _db.settings = const Settings(persistenceEnabled: true);
    } catch (e) {
      debugPrint('Database initialization failed: $e');
    }
  }

  // --- Products ---

  Stream<List<Product>> getProducts() {
    return _db
        .collection('products')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Product.fromJson(doc.data())).toList(),
        );
  }

  Future<List<Product>> getProductsOnce() async {
    final snapshot = await _db.collection('products').get();
    return snapshot.docs.map((doc) => Product.fromJson(doc.data())).toList();
  }

  Future<void> addProduct(Product product) async {
    await _db.collection('products').doc(product.id).set(product.toJson());
  }

  Future<void> updateProduct(Product product) async {
    await _db.collection('products').doc(product.id).update(product.toJson());
  }

  Future<void> deleteProduct(String productId) async {
    await _db.collection('products').doc(productId).delete();
  }

  // --- Categories & Brands ---

  Future<List<Category>> getCategories() async {
    final snapshot = await _db.collection('categories').get();
    return snapshot.docs.map((doc) => Category.fromJson(doc.data())).toList();
  }

  Future<List<Brand>> getBrands() async {
    final snapshot = await _db.collection('brands').get();
    return snapshot.docs.map((doc) => Brand.fromJson(doc.data())).toList();
  }

  Future<void> addBrand(Brand brand) async {
    await _db.collection('brands').doc(brand.id).set(brand.toJson());
  }

  Future<void> updateBrand(Brand brand) async {
    await _db.collection('brands').doc(brand.id).update(brand.toJson());
  }

  Future<void> deleteBrand(String brandId) async {
    await _db.collection('brands').doc(brandId).delete();
  }

  // --- Users ---

  Future<void> saveUser(User user) async {
    try {
      final data = user.toJson();
      data['id'] = user.id;
      await _db.collection('users').doc(user.id).set(
            data,
            SetOptions(merge: true),
          );
    } catch (e) {
      debugPrint('Save user error: $e');
      rethrow;
    }
  }

  User? _userFromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    if (!doc.exists || doc.data() == null) return null;
    try {
      return User.fromFirestore(doc.data()!, documentId: doc.id);
    } catch (e) {
      debugPrint('Parse user document error (${doc.id}): $e');
      return null;
    }
  }

  Future<User?> getUser(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      return _userFromDocument(doc);
    } catch (e) {
      debugPrint('Get user error: $e');
    }
    return null;
  }

  Future<User?> getUserByEmail(String email) async {
    if (email.isEmpty) return null;
    try {
      final snapshot = await _db
          .collection('users')
          .where('email', isEqualTo: email.trim().toLowerCase())
          .limit(1)
          .get();
      if (snapshot.docs.isEmpty) {
        // Try exact email as stored (case-sensitive legacy data)
        final legacy = await _db
            .collection('users')
            .where('email', isEqualTo: email.trim())
            .limit(1)
            .get();
        if (legacy.docs.isEmpty) return null;
        return _userFromDocument(legacy.docs.first);
      }
      return _userFromDocument(snapshot.docs.first);
    } catch (e) {
      debugPrint('Get user by email error: $e');
    }
    return null;
  }

  /// Finds profile by Auth UID, then email; migrates legacy doc id to Auth UID when needed.
  Future<User?> resolveUserProfile({
    required String authUid,
    required String email,
    String? displayName,
    String? photoUrl,
  }) async {
    User? user = await getUser(authUid);
    if (user != null) return user;

    final byEmail = await getUserByEmail(email);
    if (byEmail != null) {
      final migrated = byEmail.copyWith(
        id: authUid,
        email: email,
        profileImage: photoUrl ?? byEmail.profileImage,
      );
      await saveUser(migrated);
      return migrated;
    }

    return null;
  }

  /// Live profile updates from Firestore (cart, wishlist, addresses, etc.)
  Stream<User?> getUserStream(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      try {
        return User.fromFirestore(doc.data()!, documentId: doc.id);
      } catch (e) {
        debugPrint('User stream parse error: $e');
        return null;
      }
    });
  }

  Stream<List<User>> getAllUsers() {
    return _db.collection('users').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => _userFromDocument(doc))
              .whereType<User>()
              .toList(),
        );
  }

  // --- Orders ---

  Future<void> saveOrder(Order order) async {
    try {
      await _db.collection('orders').doc(order.id).set(order.toJson());
    } catch (e) {
      debugPrint('Save order error: $e');
      rethrow;
    }
  }

  // --- Notifications ---

  Future<void> addNotification(AppNotification notification) async {
    try {
      await _db
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toJson());
    } catch (e) {
      debugPrint('Add notification error: $e');
    }
  }

  Stream<List<AppNotification>> getUserNotificationsStream(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppNotification.fromJson(doc.data()))
              .toList(),
        );
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _db.collection('notifications').doc(notificationId).update({
      'isRead': true,
    });
  }

  Future<int> getUnreadNotificationCount(String userId) async {
    final snapshot = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();
    return snapshot.docs.length;
  }

  Stream<int> getUnreadNotificationCountStream(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // --- Image Upload ---

  Future<String> uploadProductImage(File imageFile) async {
    try {
      final fileName =
          'products/${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split('/').last}';
      final ref = _storage.ref().child(fileName);
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<String> uploadProfileImage(
    String userId,
    Uint8List imageBytes,
    String extension,
  ) async {
    try {
      final fileName = 'users/$userId/profile.$extension';
      final ref = _storage.ref().child(fileName);
      await ref.putData(imageBytes);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload profile image: $e');
    }
  }

  // --- Notifications/Orders Stream ---

  Stream<List<Order>> getOrdersStream() {
    return _db
        .collection('orders')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Order.fromJson(doc.data())).toList(),
        );
  }

  Stream<List<Order>> getOrders(String userId) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Order.fromJson(doc.data())).toList(),
        );
  }

  // --- Migration Helper ---

  Future<void> uploadMockData({
    required List<Product> products,
    required List<Category> categories,
    required List<Brand> brands,
  }) async {
    final batch = _db.batch();

    for (var product in products) {
      batch.set(_db.collection('products').doc(product.id), product.toJson());
    }
    for (var category in categories) {
      batch.set(
        _db.collection('categories').doc(category.id),
        category.toJson(),
      );
    }
    for (var brand in brands) {
      batch.set(_db.collection('brands').doc(brand.id), brand.toJson());
    }

    await batch.commit();
  }
}
