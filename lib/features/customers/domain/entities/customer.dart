class Customer {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? address;
  final double totalSpent;
  final double creditBalance;
  final double loyaltyPoints;
  final int visitCount;
  final DateTime lastVisit;
  final DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    this.totalSpent = 0.0,
    this.creditBalance = 0.0,
    this.loyaltyPoints = 0.0,
    this.visitCount = 0,
    required this.lastVisit,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'totalSpent': totalSpent,
      'creditBalance': creditBalance,
      'loyaltyPoints': loyaltyPoints,
      'visitCount': visitCount,
      'lastVisit': lastVisit.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'],
      address: map['address'],
      totalSpent: (map['totalSpent'] as num?)?.toDouble() ?? 0.0,
      creditBalance: (map['creditBalance'] as num?)?.toDouble() ?? 0.0,
      loyaltyPoints: (map['loyaltyPoints'] as num?)?.toDouble() ?? 0.0,
      visitCount: (map['visitCount'] as num?)?.toInt() ?? 0,
      lastVisit: DateTime.parse(map['lastVisit'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    double? totalSpent,
    double? creditBalance,
    double? loyaltyPoints,
    int? visitCount,
    DateTime? lastVisit,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      totalSpent: totalSpent ?? this.totalSpent,
      creditBalance: creditBalance ?? this.creditBalance,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      visitCount: visitCount ?? this.visitCount,
      lastVisit: lastVisit ?? this.lastVisit,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
