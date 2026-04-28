import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final DateTime? lastLoginAt;
  final DateTime createdAt;
  final bool isActive;
  final List<String> features;
  final DateTime licenseExpiry;
  final String deviceId;
  final bool isEmailVerified;

  const User({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.lastLoginAt,
    required this.createdAt,
    this.isActive = true,
    this.features = const [],
    required this.licenseExpiry,
    required this.deviceId,
    this.isEmailVerified = false,
  });

  /// Check if user has access to a specific feature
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

  /// Create a copy with updated values
  User copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? lastLoginAt,
    DateTime? createdAt,
    bool? isActive,
    List<String>? features,
    DateTime? licenseExpiry,
    String? deviceId,
    bool? isEmailVerified,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      features: features ?? this.features,
      licenseExpiry: licenseExpiry ?? this.licenseExpiry,
      deviceId: deviceId ?? this.deviceId,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
    );
  }

  /// Convert User to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
      'features': features,
      'licenseExpiry': licenseExpiry.toIso8601String(),
      'deviceId': deviceId,
      'isEmailVerified': isEmailVerified,
    };
  }

  /// Create User from JSON (Firestore)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      lastLoginAt: json['lastLoginAt'] != null 
          ? DateTime.parse(json['lastLoginAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isActive: json['isActive'] as bool? ?? true,
      features: (json['features'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ?? [],
      licenseExpiry: DateTime.parse(json['licenseExpiry'] as String),
      deviceId: json['deviceId'] as String,
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        photoUrl,
        lastLoginAt,
        createdAt,
        isActive,
        features,
        licenseExpiry,
        deviceId,
        isEmailVerified,
      ];

  @override
  String toString() {
    return 'User(id: $id, email: $email, isActive: $isActive, features: ${features.length})';
  }
}
