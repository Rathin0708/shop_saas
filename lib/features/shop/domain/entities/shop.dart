class Shop {
  final String id;
  final String name;
  final String type; // e.g., Supermarket, Restaurant
  final String ownerId;
  final String address;
  final String phone;
  final String? email;
  final String currencySymbol;
  final DateTime createdAt;
  final bool isSubscribed;
  final DateTime? subscriptionExpiry;

  Shop({
    required this.id,
    required this.name,
    required this.type,
    required this.ownerId,
    required this.address,
    required this.phone,
    this.email,
    this.currencySymbol = '₹',
    required this.createdAt,
    this.isSubscribed = false,
    this.subscriptionExpiry,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'ownerId': ownerId,
      'address': address,
      'phone': phone,
      'email': email,
      'currencySymbol': currencySymbol,
      'createdAt': createdAt.toIso8601String(),
      'isSubscribed': isSubscribed,
      'subscriptionExpiry': subscriptionExpiry?.toIso8601String(),
    };
  }

  factory Shop.fromMap(Map<String, dynamic> map) {
    return Shop(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      ownerId: map['ownerId'] ?? '',
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'],
      currencySymbol: map['currencySymbol'] ?? '₹',
      createdAt: DateTime.parse(map['createdAt']),
      isSubscribed: map['isSubscribed'] ?? false,
      subscriptionExpiry: map['subscriptionExpiry'] != null ? DateTime.parse(map['subscriptionExpiry']) : null,
    );
  }
}
