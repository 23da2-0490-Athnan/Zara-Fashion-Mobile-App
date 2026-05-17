import '../models/product.dart';

/// Safe Firestore-friendly product serialization for cart/wishlist.
class ProductJsonHelper {
  static Map<String, dynamic> toMap(Product product) => {
        'id': product.id,
        'name': product.name,
        'description': product.description,
        'brand': product.brand,
        'category': product.category,
        'subCategory': product.subCategory,
        'price': product.price,
        'salePrice': product.salePrice,
        'discountPercent': product.discountPercent,
        'images': product.images,
        'variations': product.variations?.map((v) => v.toJson()).toList(),
        'stock': product.stock,
        'isFeatured': product.isFeatured,
        'rating': product.rating,
      };

  static Product fromMap(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Product',
      description: json['description']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      subCategory: json['subCategory']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      salePrice: json['salePrice'] != null
          ? (json['salePrice'] as num).toDouble()
          : null,
      discountPercent: json['discountPercent'] as int?,
      images: json['images'] is List
          ? List<String>.from(json['images'].map((e) => e.toString()))
          : [],
      variations: json['variations'] is List
          ? (json['variations'] as List)
              .whereType<Map>()
              .map((v) => ProductVariation.fromJson(
                    Map<String, dynamic>.from(v),
                  ))
              .toList()
          : null,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      isFeatured: json['isFeatured'] == true,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
    );
  }
}
