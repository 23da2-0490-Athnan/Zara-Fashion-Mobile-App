class Product {
  final String id;
  final String name;
  final String description;
  final String brand;
  final String category;
  final String subCategory;
  final double price;
  final double? salePrice;
  final int? discountPercent;
  final List<String> images;
  final List<ProductVariation>? variations;
  final int stock;
  final bool isFeatured;
  final double rating;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.brand,
    required this.category,
    required this.subCategory,
    required this.price,
    this.salePrice,
    this.discountPercent,
    required this.images,
    this.variations,
    required this.stock,
    this.isFeatured = false,
    this.rating = 0.0,
  });

  double get effectivePrice => salePrice ?? price;
  bool get hasDiscount => salePrice != null && salePrice! < price;
  bool get inStock => stock > 0;
  String get mainImage => images.isNotEmpty ? images[0] : '';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'brand': brand,
        'category': category,
        'subCategory': subCategory,
        'price': price,
        'salePrice': salePrice,
        'discountPercent': discountPercent,
        'images': images,
        'variations': variations?.map((v) => v.toJson()).toList(),
        'stock': stock,
        'isFeatured': isFeatured,
        'rating': rating,
      };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        brand: json['brand'],
        category: json['category'],
        subCategory: json['subCategory'],
        price: (json['price'] as num).toDouble(),
        salePrice: json['salePrice'] != null
            ? (json['salePrice'] as num).toDouble()
            : null,
        discountPercent: json['discountPercent'],
        images: List<String>.from(json['images']),
        variations: (json['variations'] as List?)
            ?.map((v) => ProductVariation.fromJson(v))
            .toList(),
        stock: json['stock'],
        isFeatured: json['isFeatured'] ?? false,
        rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      );
}

class ProductVariation {
  final String id;
  final String type; // 'color' or 'storage'
  final String value;
  final double? priceAdjustment;
  final int stock;

  ProductVariation({
    this.id = '',
    required this.type,
    required this.value,
    this.priceAdjustment,
    required this.stock,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'value': value,
        'priceAdjustment': priceAdjustment,
        'stock': stock,
      };

  factory ProductVariation.fromJson(Map<String, dynamic> json) =>
      ProductVariation(
        id: json['id'] ?? '',
        type: json['type'],
        value: json['value'],
        priceAdjustment: json['priceAdjustment'] != null
            ? (json['priceAdjustment'] as num).toDouble()
            : null,
        stock: json['stock'],
      );
}

class Brand {
  final String id;
  final String name;
  final String logo;
  final int productCount;
  final bool isVerified;

  Brand({
    required this.id,
    required this.name,
    required this.logo,
    required this.productCount,
    this.isVerified = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'logo': logo,
        'productCount': productCount,
        'isVerified': isVerified,
      };

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
        id: json['id'],
        name: json['name'],
        logo: json['logo'],
        productCount: json['productCount'],
        isVerified: json['isVerified'] ?? false,
      );
}

class Category {
  final String id;
  final String name;
  final String icon;

  Category({
    required this.id,
    required this.name,
    required this.icon,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
      };

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'],
        name: json['name'],
        icon: json['icon'],
      );
}