import 'product.dart';
import 'cart.dart';
import 'payment_card.dart';
import '../utils/product_json_helper.dart';

class User {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String gender;
  final String? profileImage;
  final String role; // 'user' or 'admin'
  final List<Address> addresses;
  final List<Product> wishlist;
  final List<CartItem> cart;
  final List<PaymentCard> paymentCards;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.gender,
    this.profileImage,
    this.role = 'user',
    this.addresses = const [],
    this.wishlist = const [],
    this.cart = const [],
    this.paymentCards = const [],
  });

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phoneNumber': phoneNumber,
    'gender': gender,
    'profileImage': profileImage,
    'role': role,
    'addresses': addresses.map((a) => a.toJson()).toList(),
    'wishlist': wishlist.map((p) => p.toJson()).toList(),
    'cart': cart.map((c) => c.toJson()).toList(),
    'paymentCards': paymentCards.map((c) => c.toJson()).toList(),
  };

  factory User.fromJson(Map<String, dynamic> json, {String? documentId}) {
    return User.fromFirestore(json, documentId: documentId ?? json['id']?.toString());
  }

  /// Parses Firestore user docs even when some fields are missing or id mismatches doc path.
  factory User.fromFirestore(Map<String, dynamic> json, {required String? documentId}) {
    final id = (json['id'] ?? documentId ?? '').toString();
    List<T> safeList<T>(
      dynamic raw,
      T Function(Map<String, dynamic>) fromMap,
    ) {
      if (raw is! List) return [];
      final out = <T>[];
      for (final item in raw) {
        if (item is Map<String, dynamic>) {
          try {
            out.add(fromMap(item));
          } catch (_) {}
        } else if (item is Map) {
          try {
            out.add(fromMap(Map<String, dynamic>.from(item)));
          } catch (_) {}
        }
      }
      return out;
    }

    return User(
      id: id.isNotEmpty ? id : (documentId ?? ''),
      firstName: json['firstName']?.toString() ?? 'User',
      lastName: json['lastName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      gender: json['gender']?.toString() ?? 'Not specified',
      profileImage: json['profileImage']?.toString(),
      role: json['role']?.toString() ?? 'user',
      addresses: safeList(json['addresses'], Address.fromJson),
      wishlist: safeList(
        json['wishlist'],
        (m) => ProductJsonHelper.fromMap(m),
      ),
      cart: safeList(json['cart'], CartItem.fromJson),
      paymentCards: safeList(json['paymentCards'], PaymentCard.fromJson),
    );
  }

  User copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? gender,
    String? profileImage,
    String? role,
    List<Address>? addresses,
    List<Product>? wishlist,
    List<CartItem>? cart,
    List<PaymentCard>? paymentCards,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      gender: gender ?? this.gender,
      profileImage: profileImage ?? this.profileImage,
      role: role ?? this.role,
      addresses: addresses ?? this.addresses,
      wishlist: wishlist ?? this.wishlist,
      cart: cart ?? this.cart,
      paymentCards: paymentCards ?? this.paymentCards,
    );
  }
}

class Address {
  final String id;
  final String name;
  final String phoneNumber;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  Address({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.isDefault = false,
  });

  String get fullAddress => '$street, $city, $state $postalCode';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phoneNumber': phoneNumber,
    'street': street,
    'city': city,
    'state': state,
    'postalCode': postalCode,
    'country': country,
    'isDefault': isDefault,
  };

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    id: json['id'],
    name: json['name'],
    phoneNumber: json['phoneNumber'],
    street: json['street'],
    city: json['city'],
    state: json['state'],
    postalCode: json['postalCode'],
    country: json['country'],
    isDefault: json['isDefault'] ?? false,
  );
}
