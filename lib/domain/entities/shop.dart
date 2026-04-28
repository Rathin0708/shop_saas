import 'package:equatable/equatable.dart';

class Shop extends Equatable {
  final String id;
  final String email;
  final String shopName;
  final String? ownerName;
  final String? phone;
  final String? address;
  final List<String> features;
  final DateTime licenseExpiry;
  final String deviceId;
  final DateTime createdAt;
  final DateTime? lastActiveAt;
  final bool isActive;
  final Map<String, dynamic>? settings;

  const Shop({
    required this.id,
    required this.email,
    required this.shopName,
    this.ownerName,
    this.phone,
    this.address,
    this.features = const [],
    required this.licenseExpiry,
    required this.deviceId,
    required this.createdAt,
    this.lastActiveAt,
    this.isActive = true,
    this.settings,
  });

  /// Check if shop has access to a specific feature
  bool hasAccess(String feature) {
    if (!isActive) return false;
    if (_isLicenseExpired()) return false;
    return features.contains(feature);
  }

  /// Check if license is expired
  bool _isLicenseExpired() {
    return DateTime.now().isAfter(licenseExpiry);
  }

  /// Check if license is expired (public method)
  bool get isLicenseExpired => _isLicenseExpired();

  /// Get days until license expires
  int get daysUntilExpiry {
    final now = DateTime.now();
    if (now.isAfter(licenseExpiry)) return 0;
    
    final difference = licenseExpiry.difference(now);
    return difference.inDays;
  }

  /// Check if license is expiring soon (within 7 days)
  bool get isLicenseExpiringSoon {
    return daysUntilExpiry <= 7 && daysUntilExpiry > 0;
  }

  /// Get shop status
  ShopStatus get status {
    if (!isActive) return ShopStatus.inactive;
    if (_isLicenseExpired()) return ShopStatus.expired;
    if (isLicenseExpiringSoon) return ShopStatus.expiringSoon;
    return ShopStatus.active;
  }

  /// Create a copy with updated values
  Shop copyWith({
    String? id,
    String? email,
    String? shopName,
    String? ownerName,
    String? phone,
    String? address,
    List<String>? features,
    DateTime? licenseExpiry,
    String? deviceId,
    DateTime? createdAt,
    DateTime? lastActiveAt,
    bool? isActive,
    Map<String, dynamic>? settings,
  }) {
    return Shop(
      id: id ?? this.id,
      email: email ?? this.email,
      shopName: shopName ?? this.shopName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      features: features ?? this.features,
      licenseExpiry: licenseExpiry ?? this.licenseExpiry,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      isActive: isActive ?? this.isActive,
      settings: settings ?? this.settings,
    );
  }

  /// Convert Shop to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'shopName': shopName,
      'ownerName': ownerName,
      'phone': phone,
      'address': address,
      'features': features,
      'licenseExpiry': licenseExpiry.toIso8601String(),
      'deviceId': deviceId,
      'createdAt': createdAt.toIso8601String(),
      'lastActiveAt': lastActiveAt?.toIso8601String(),
      'isActive': isActive,
      'settings': settings,
    };
  }

  /// Create Shop from JSON (Firestore)
  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'] as String,
      email: json['email'] as String,
      shopName: json['shopName'] as String,
      ownerName: json['ownerName'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      features: (json['features'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ?? [],
      licenseExpiry: DateTime.parse(json['licenseExpiry'] as String),
      deviceId: json['deviceId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastActiveAt: json['lastActiveAt'] != null
          ? DateTime.parse(json['lastActiveAt'] as String)
          : null,
      isActive: json['isActive'] as bool? ?? true,
      settings: json['settings'] as Map<String, dynamic>?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        shopName,
        ownerName,
        phone,
        address,
        features,
        licenseExpiry,
        deviceId,
        createdAt,
        lastActiveAt,
        isActive,
        settings,
      ];

  @override
  String toString() {
    return 'Shop(id: $id, shopName: $shopName, email: $email, status: $status)';
  }
}

enum ShopStatus {
  active,
  expired,
  expiringSoon,
  inactive,
}

extension ShopStatusExtension on ShopStatus {
  String get displayName {
    switch (this) {
      case ShopStatus.active:
        return 'Active';
      case ShopStatus.expired:
        return 'Expired';
      case ShopStatus.expiringSoon:
        return 'Expiring Soon';
      case ShopStatus.inactive:
        return 'Inactive';
    }
  }

  String get description {
    switch (this) {
      case ShopStatus.active:
        return 'License is active and valid';
      case ShopStatus.expired:
        return 'License has expired';
      case ShopStatus.expiringSoon:
        return 'License expires soon';
      case ShopStatus.inactive:
        return 'Shop is inactive';
    }
  }
}
