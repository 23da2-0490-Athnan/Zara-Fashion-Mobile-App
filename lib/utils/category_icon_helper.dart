import 'package:flutter/material.dart';

class CategoryIconHelper {
  static Widget buildIcon(String name, String iconPath, {double size = 28}) {
    if (iconPath.startsWith('assets/')) {
      return Image.asset(
        iconPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(_materialIcon(name), size: size, color: Colors.white),
      );
    }

    final asset = _assetForName(name);
    if (asset != null) {
      return Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(_materialIcon(name), size: size, color: Colors.white),
      );
    }

    return Icon(_materialIcon(name), size: size, color: Colors.white);
  }

  static String? _assetForName(String name) {
    final n = name.toLowerCase();
    if (n.contains('women') || n.contains('woman')) return 'assets/Icones/woman.png';
    if (n.contains('men') || n.contains('man')) return 'assets/Icones/man.png';
    if (n.contains('kid') || n.contains('child') || n.contains('baby')) {
      return 'assets/Icones/baby-boy.png';
    }
    if (n.contains('shoe')) return 'assets/Icones/shoes.png';
    return null;
  }

  static IconData _materialIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('women') || n.contains('woman')) return Icons.woman_rounded;
    if (n.contains('men') || n.contains('man')) return Icons.man_rounded;
    if (n.contains('kid') || n.contains('child')) return Icons.child_care_rounded;
    if (n.contains('bag')) return Icons.shopping_bag_rounded;
    if (n.contains('shoe')) return Icons.ice_skating_rounded;
    if (n.contains('accessor')) return Icons.watch_rounded;
    if (n.contains('sale')) return Icons.local_offer_rounded;
    if (n.contains('new')) return Icons.fiber_new_rounded;
    return Icons.category_rounded;
  }
}
