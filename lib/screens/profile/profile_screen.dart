import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/user.dart' as app_user;
import '../../providers/app_provider.dart';
import '../../utils/theme.dart';
import '../auth/sign_in_screen.dart';
import '../cart/cart_screen.dart';
import 'edit_profile_screen.dart';
import 'address_screen.dart';
import 'orders_screen.dart';
import 'notifications_screen.dart';
import 'privacy_screen.dart';
import 'payment_cards_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  StreamSubscription<app_user.User?>? _userSubscription;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshProfile();
      _listenToUserStream();
    });
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }

  void _listenToUserStream() {
    final uid = fb_auth.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final provider = Provider.of<AppProvider>(context, listen: false);
    _userSubscription?.cancel();
    _userSubscription =
        provider.databaseService.getUserStream(uid).listen(
      (user) {
        if (!mounted) return;
        if (user != null) {
          provider.authService.syncCurrentUserFromDatabase(user);
          provider.refresh();
          setState(() {
            _isLoading = false;
            _loadError = null;
          });
        }
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _loadError = 'Could not connect to database.';
        });
      },
    );
  }

  Future<void> _refreshProfile() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      await provider.authService.init();
      await provider.refreshUserProfile();
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (provider.authService.currentUser == null) {
            _loadError =
                'Profile not found. Sign out and sign in again, or tap Retry.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = 'Could not refresh profile.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final firebaseUser = fb_auth.FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      return Scaffold(
        backgroundColor: AppColors.scaffold,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Please sign in', style: AppTextStyles.heading2()),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const SignInScreen()),
                    (route) => false,
                  );
                },
                child: const Text('Sign In'),
              ),
            ],
          ),
        ),
      );
    }

    if (_isLoading && provider.authService.currentUser == null) {
      return const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.white),
        ),
      );
    }

    if (_loadError != null && provider.authService.currentUser == null) {
      return Scaffold(
        backgroundColor: AppColors.primary,
        body: _ProfileError(message: _loadError!, onRetry: _refreshProfile),
      );
    }

    final user = provider.authService.currentUser;
    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.primary,
        body: _ProfileError(
          message: 'Profile not found in database.',
          onRetry: _refreshProfile,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refreshProfile,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _ProfileHeader(
                user: user,
                onEdit: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  );
                  if (mounted) await _refreshProfile();
                },
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(
                      AppConstants.paddingMedium,
                    ),
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'Account Settings',
                        style: AppTextStyles.subtitle(
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _SettingsTile(
                        icon: Icons.location_on_outlined,
                        title: 'My Addresses',
                        subtitle:
                            '${user.addresses.length} saved address(es)',
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddressScreen(),
                            ),
                          );
                          if (mounted) await _refreshProfile();
                        },
                      ),
                      _SettingsTile(
                        icon: Icons.shopping_cart_outlined,
                        title: 'My Cart',
                        subtitle: '${user.cart.length} item(s) in cart',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CartScreen(),
                            ),
                          );
                        },
                      ),
                      _SettingsTile(
                        icon: Icons.shopping_bag_outlined,
                        title: 'My Orders',
                        subtitle: 'View order history from database',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OrdersScreen(),
                            ),
                          );
                        },
                      ),
                      _SettingsTile(
                        icon: Icons.credit_card_outlined,
                        title: 'Payment Methods',
                        subtitle:
                            '${user.paymentCards.length} saved card(s)',
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PaymentCardsScreen(),
                            ),
                          );
                          if (mounted) await _refreshProfile();
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'App Settings',
                        style: AppTextStyles.subtitle(
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _SettingsTile(
                        icon: Icons.notifications_outlined,
                        title: 'Notifications',
                        subtitle: 'Order updates from Firestore',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );
                        },
                      ),
                      _SettingsTile(
                        icon: Icons.security_outlined,
                        title: 'Account Privacy',
                        subtitle: 'Manage data usage and privacy',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PrivacyScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () async {
                            await provider.logout();
                            if (!context.mounted) return;
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const SignInScreen(),
                              ),
                              (route) => false,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.errorRed,
                            side: const BorderSide(color: AppColors.errorRed),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Logout'),
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final app_user.User user;
  final VoidCallback onEdit;

  const _ProfileHeader({required this.user, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 3),
                ),
                child: ClipOval(
                  child: user.profileImage != null &&
                          user.profileImage!.isNotEmpty
                      ? Image.network(
                          user.profileImage!,
                          fit: BoxFit.cover,
                          width: 88,
                          height: 88,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.person,
                            size: 48,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(
                          Icons.person,
                          size: 48,
                          color: AppColors.primary,
                        ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            user.fullName,
            style: AppTextStyles.heading2(color: AppColors.white),
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: AppTextStyles.caption(color: AppColors.surfaceBlue),
          ),
          if (user.phoneNumber.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              user.phoneNumber,
              style: AppTextStyles.caption(
                color: AppColors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onEdit,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.white,
              side: const BorderSide(color: AppColors.white),
            ),
            child: const Text('Edit Profile'),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Icon(icon, color: AppColors.primary, size: 26),
      title: Text(
        title,
        style: AppTextStyles.body(color: AppColors.textDark).copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(subtitle, style: AppTextStyles.caption()),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }
}

class _ProfileError extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ProfileError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.white),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body(color: AppColors.white),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
