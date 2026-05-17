import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'database_service.dart';
import 'backend_bootstrap_service.dart';
import '../models/user.dart';
import '../models/payment_card.dart';

class AuthService {
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  final DatabaseService _db = DatabaseService();

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _auth.currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';

  GoogleSignIn get googleSignIn => _googleSignIn;

  // Initialize - check if user is already logged in
  Future<void> init() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return;

    _currentUser = await _loadOrCreateFirestoreUser(firebaseUser);
  }

  /// Ensures Firestore profile exists and matches Firebase Auth UID.
  Future<User?> _loadOrCreateFirestoreUser(
    fb_auth.User firebaseUser, {
    String? firstName,
    String? lastName,
    String? phoneNumber,
  }) async {
    final email = firebaseUser.email?.trim() ?? '';
    if (email.isEmpty) {
      debugPrint('Firebase user has no email — cannot load profile.');
      return null;
    }

    final resolved = await _db.resolveUserProfile(
      authUid: firebaseUser.uid,
      email: email,
      displayName: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
    );

    if (resolved != null) {
      return resolved;
    }

    if (email == BackendBootstrapService.adminEmail) {
      final admin = User(
        id: firebaseUser.uid,
        firstName: 'System',
        lastName: 'Admin',
        email: BackendBootstrapService.adminEmail,
        phoneNumber: '',
        gender: 'N/A',
        role: 'admin',
        profileImage: firebaseUser.photoURL,
      );
      await _db.saveUser(admin);
      return admin;
    }

    final display = firebaseUser.displayName ?? '';
    final nameParts = display.trim().split(RegExp(r'\s+'));
    final user = User(
      id: firebaseUser.uid,
      firstName:
          firstName ??
          (nameParts.isNotEmpty ? nameParts.first : email.split('@').first),
      lastName:
          lastName ??
          (nameParts.length > 1 ? nameParts.sublist(1).join(' ') : ''),
      email: email,
      phoneNumber: phoneNumber ?? '',
      gender: 'Not specified',
      role: 'user',
      profileImage: firebaseUser.photoURL,
    );
    await _db.saveUser(user);
    return user;
  }

  // Sign In
  Future<String?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        return 'Unknown authentication error';
      }

      _currentUser = await _loadOrCreateFirestoreUser(credential.user!);
      if (_currentUser == null) {
        return 'Could not load your profile from the database. Please try again.';
      }
      return null;
    } on fb_auth.FirebaseAuthException catch (e) {
      debugPrint('Sign in error: ${e.code} - ${e.message}');
      return e.message ?? 'An error occurred during sign in';
    } catch (e) {
      debugPrint('General sign in error: $e');
      return 'An unexpected error occurred: $e';
    }
  }

  // Sign Up
  Future<String?> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        return 'Unknown registration error';
      }

      final existing = await _db.resolveUserProfile(
        authUid: credential.user!.uid,
        email: email.trim(),
      );

      if (existing != null) {
        _currentUser = existing.copyWith(
          firstName: firstName,
          lastName: lastName,
          phoneNumber: phoneNumber,
        );
        await _db.saveUser(_currentUser!);
      } else {
        final newUser = User(
          id: credential.user!.uid,
          firstName: firstName,
          lastName: lastName,
          email: email.trim(),
          phoneNumber: phoneNumber,
          gender: 'Not specified',
          role: email.trim() == BackendBootstrapService.adminEmail
              ? 'admin'
              : 'user',
        );
        await _db.saveUser(newUser);
        _currentUser = newUser;
      }
      return null;
    } on fb_auth.FirebaseAuthException catch (e) {
      debugPrint('Sign up error: ${e.code} - ${e.message}');
      return e.message ?? 'An error occurred during registration';
    } catch (e) {
      debugPrint('General sign up error: $e');
      return 'An unexpected error occurred: $e';
    }
  }

  // Update User Profile
  Future<void> updateUser(User user) async {
    await _db.saveUser(user);
    _currentUser = user;
  }

  /// Reload profile from Firestore (after edit or on profile screen open).
  Future<void> refreshCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      _currentUser = null;
      return;
    }
    final user = await _loadOrCreateFirestoreUser(firebaseUser);
    if (user != null) {
      _currentUser = user;
    }
  }

  /// Sync in-memory user when Firestore stream emits (UI layer only).
  void syncCurrentUserFromDatabase(User user) {
    _currentUser = user;
  }

  /// Google Sign-In + Sign-Up (same flow: login if exists, create profile if new).
  Future<String?> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return 'Google sign-in cancelled';
      }

      final googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null) {
        await _googleSignIn.signOut();
        return 'Google sign-in failed: missing ID token. Check Firebase Google provider setup.';
      }

      final credential = fb_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        return 'Google sign-in failed';
      }

      final nameParts = (googleUser.displayName ?? '').trim().split(
        RegExp(r'\s+'),
      );
      _currentUser = await _loadOrCreateFirestoreUser(
        firebaseUser,
        firstName: nameParts.isNotEmpty ? nameParts.first : null,
        lastName: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : null,
      );

      if (_currentUser == null) {
        return 'Could not create or load your profile in the database.';
      }

      if (googleUser.photoUrl != null &&
          googleUser.photoUrl!.isNotEmpty &&
          (_currentUser!.profileImage == null ||
              _currentUser!.profileImage!.isEmpty)) {
        _currentUser = _currentUser!.copyWith(
          profileImage: googleUser.photoUrl,
        );
        await _db.saveUser(_currentUser!);
      }

      return null;
    } on fb_auth.FirebaseAuthException catch (e) {
      debugPrint('Google sign in error: ${e.code} - ${e.message}');
      return e.message ?? 'An error occurred during Google sign in';
    } catch (e) {
      debugPrint('General Google sign in error: $e');
      return 'Google sign-in failed: $e';
    }
  }

  // --- Payment Cards ---

  Future<void> addPaymentCard(PaymentCard card) async {
    if (_currentUser == null) return;

    final cards = List<PaymentCard>.from(_currentUser!.paymentCards);

    if (card.isDefault) {
      for (var i = 0; i < cards.length; i++) {
        cards[i] = cards[i].copyWith(isDefault: false);
      }
    }

    if (cards.isEmpty) {
      cards.add(card.copyWith(isDefault: true));
    } else {
      cards.add(card);
    }

    await updateUser(_currentUser!.copyWith(paymentCards: cards));
  }

  Future<void> removePaymentCard(String cardId) async {
    if (_currentUser == null) return;

    final cards = List<PaymentCard>.from(_currentUser!.paymentCards);
    cards.removeWhere((c) => c.id == cardId);
    await updateUser(_currentUser!.copyWith(paymentCards: cards));
  }

  Future<void> setDefaultCard(String cardId) async {
    if (_currentUser == null) return;

    final cards = List<PaymentCard>.from(_currentUser!.paymentCards);
    for (var i = 0; i < cards.length; i++) {
      cards[i] = cards[i].copyWith(isDefault: cards[i].id == cardId);
    }
    await updateUser(_currentUser!.copyWith(paymentCards: cards));
  }

  Future<void> updateProfileImage(String imageUrl) async {
    if (_currentUser == null) return;
    await updateUser(_currentUser!.copyWith(profileImage: imageUrl));
  }

  Future<void> addAddress(Address address) async {
    if (_currentUser == null) return;

    final addresses = List<Address>.from(_currentUser!.addresses);

    if (address.isDefault) {
      for (var i = 0; i < addresses.length; i++) {
        addresses[i] = addresses[i].copyWith(isDefault: false);
      }
    }

    addresses.add(address);
    await updateUser(_currentUser!.copyWith(addresses: addresses));
  }

  Future<void> updateAddress(Address address) async {
    if (_currentUser == null) return;

    final addresses = List<Address>.from(_currentUser!.addresses);
    final index = addresses.indexWhere((a) => a.id == address.id);

    if (index != -1) {
      if (address.isDefault) {
        for (var i = 0; i < addresses.length; i++) {
          if (i != index) {
            addresses[i] = addresses[i].copyWith(isDefault: false);
          }
        }
      }

      addresses[index] = address;
      await updateUser(_currentUser!.copyWith(addresses: addresses));
    }
  }

  Future<void> deleteAddress(String addressId) async {
    if (_currentUser == null) return;

    final addresses = List<Address>.from(_currentUser!.addresses);
    addresses.removeWhere((a) => a.id == addressId);
    await updateUser(_currentUser!.copyWith(addresses: addresses));
  }

  Future<void> logout() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      _currentUser = null;
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return true;
    } catch (e) {
      return false;
    }
  }
}

extension AddressExtension on Address {
  Address copyWith({bool? isDefault}) {
    return Address(
      id: id,
      name: name,
      phoneNumber: phoneNumber,
      street: street,
      city: city,
      state: state,
      postalCode: postalCode,
      country: country,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
