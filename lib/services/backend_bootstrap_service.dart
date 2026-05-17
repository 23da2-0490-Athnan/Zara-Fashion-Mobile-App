import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/foundation.dart';

import '../models/user.dart';
import 'database_service.dart';

class BackendBootstrapService {
  BackendBootstrapService({required DatabaseService databaseService})
    : _databaseService = databaseService;

  static const String adminEmail = 'admin@zarafashion.com';
  static const String adminPassword = 'Admin@12345';

  final DatabaseService _databaseService;
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;

  Future<void> run() async {
    final products = await _databaseService.getProductsOnce();
    if (products.isNotEmpty) {
      return;
    }

    final signedInBefore = _auth.currentUser != null;
    var signedInByBootstrap = false;

    try {
      if (!signedInBefore) {
        signedInByBootstrap = await _ensureAdminAuthSession();
      }

      final adminUser = _auth.currentUser;
      if (adminUser == null) {
        throw StateError('Admin authentication failed during bootstrap.');
      }

      await _databaseService.saveUser(_adminProfile(adminUser.uid));
    } catch (e) {
      debugPrint('Backend bootstrap failed: $e');
      rethrow;
    } finally {
      if (signedInByBootstrap && _auth.currentUser != null) {
        await _auth.signOut();
      }
    }
  }

  Future<bool> _ensureAdminAuthSession() async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: adminEmail,
        password: adminPassword,
      );
      return true;
    } on fb_auth.FirebaseAuthException catch (e) {
      if (e.code == 'operation-not-allowed') {
        throw StateError(
          'Enable Email/Password sign-in in Firebase Authentication to run bootstrap seeding.',
        );
      }
      if (e.code != 'user-not-found' && e.code != 'invalid-credential') {
        rethrow;
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: adminEmail,
        password: adminPassword,
      );

      if (credential.user == null) {
        throw StateError('Failed to create admin user.');
      }

      return true;
    }
  }

  User _adminProfile(String uid) {
    return User(
      id: uid,
      firstName: 'System',
      lastName: 'Admin',
      email: adminEmail,
      phoneNumber: '+10000000000',
      gender: 'N/A',
      role: 'admin',
      addresses: [
        Address(
          id: 'admin-address-1',
          name: 'Zara Admin',
          phoneNumber: '+10000000000',
          street: 'Head Office Street 1',
          city: 'Global',
          state: 'HQ',
          postalCode: '00001',
          country: 'UAE',
          isDefault: true,
        ),
      ],
    );
  }
}
