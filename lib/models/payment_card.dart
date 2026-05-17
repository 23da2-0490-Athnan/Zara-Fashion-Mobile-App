class PaymentCard {
  final String id;
  final String cardHolderName;
  final String lastFourDigits;
  final String expiryMonth;
  final String expiryYear;
  final String cardType; // 'Visa', 'MasterCard', etc.
  final bool isDefault;

  PaymentCard({
    required this.id,
    required this.cardHolderName,
    required this.lastFourDigits,
    required this.expiryMonth,
    required this.expiryYear,
    required this.cardType,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'cardHolderName': cardHolderName,
    'lastFourDigits': lastFourDigits,
    'expiryMonth': expiryMonth,
    'expiryYear': expiryYear,
    'cardType': cardType,
    'isDefault': isDefault,
  };

  factory PaymentCard.fromJson(Map<String, dynamic> json) => PaymentCard(
    id: json['id'],
    cardHolderName: json['cardHolderName'],
    lastFourDigits: json['lastFourDigits'],
    expiryMonth: json['expiryMonth'],
    expiryYear: json['expiryYear'],
    cardType: json['cardType'],
    isDefault: json['isDefault'] ?? false,
  );

  PaymentCard copyWith({bool? isDefault}) {
    return PaymentCard(
      id: id,
      cardHolderName: cardHolderName,
      lastFourDigits: lastFourDigits,
      expiryMonth: expiryMonth,
      expiryYear: expiryYear,
      cardType: cardType,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  String get displayNumber => '**** **** **** $lastFourDigits';
  String get displayExpiry => '$expiryMonth/$expiryYear';
}
