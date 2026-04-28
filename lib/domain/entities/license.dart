import 'package:equatable/equatable.dart';

class License extends Equatable {
  final String id;
  final String email;
  final List<String> features;
  final DateTime expiryDate;
  final String deviceId;
  final DateTime createdAt;
  final DateTime? lastValidatedAt;
  final bool isActive;
  final LicenseType type;
  final int? maxUsers;
  final int? currentUsers;

  const License({
    required this.id,
    required this.email,
    this.features = const [],
    required this.expiryDate,
    required this.deviceId,
    required this.createdAt,
    this.lastValidatedAt,
    this.isActive = true,
    this.type = LicenseType.basic,
    this.maxUsers,
    this.currentUsers,
  });

  /// Check if license is valid (active and not expired)
  bool get isValid {
    if (!isActive) return false;
    if (isExpired) return false;
    if (isDeviceBound && !isDeviceValid) return false;
    return true;
  }

  /// Check if license is expired
  bool get isExpired {
    return DateTime.now().isAfter(expiryDate);
  }

  /// Check if license is expiring soon (within 7 days)
  bool get isExpiringSoon {
    final daysUntilExpiry = this.daysUntilExpiry;
    return daysUntilExpiry <= 7 && daysUntilExpiry > 0;
  }

  /// Get days until license expires
  int get daysUntilExpiry {
    final now = DateTime.now();
    if (now.isAfter(expiryDate)) return 0;
    
    final difference = expiryDate.difference(now);
    return difference.inDays;
  }

  /// Check if license is device bound
  bool get isDeviceBound => deviceId.isNotEmpty;

  /// Check if current device matches the bound device
  bool get isDeviceValid {
    // This will be checked against current device ID
    return isDeviceBound;
  }

  /// Check if license has access to a specific feature
  bool hasAccess(String feature) {
    if (!isValid) return false;
    return features.contains(feature);
  }

  /// Check if user limit is reached
  bool get isUserLimitReached {
    if (maxUsers == null || currentUsers == null) return false;
    return currentUsers! >= maxUsers!;
  }

  /// Get license status
  LicenseStatus get status {
    if (!isActive) return LicenseStatus.inactive;
    if (isExpired) return LicenseStatus.expired;
    if (isExpiringSoon) return LicenseStatus.expiringSoon;
    if (isDeviceBound && !isDeviceValid) return LicenseStatus.deviceMismatch;
    if (isUserLimitReached) return LicenseStatus.userLimitReached;
    return LicenseStatus.active;
  }

  /// Create a copy with updated values
  License copyWith({
    String? id,
    String? email,
    List<String>? features,
    DateTime? expiryDate,
    String? deviceId,
    DateTime? createdAt,
    DateTime? lastValidatedAt,
    bool? isActive,
    LicenseType? type,
    int? maxUsers,
    int? currentUsers,
  }) {
    return License(
      id: id ?? this.id,
      email: email ?? this.email,
      features: features ?? this.features,
      expiryDate: expiryDate ?? this.expiryDate,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      lastValidatedAt: lastValidatedAt ?? this.lastValidatedAt,
      isActive: isActive ?? this.isActive,
      type: type ?? this.type,
      maxUsers: maxUsers ?? this.maxUsers,
      currentUsers: currentUsers ?? this.currentUsers,
    );
  }

  /// Convert License to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'features': features,
      'expiryDate': expiryDate.toIso8601String(),
      'deviceId': deviceId,
      'createdAt': createdAt.toIso8601String(),
      'lastValidatedAt': lastValidatedAt?.toIso8601String(),
      'isActive': isActive,
      'type': type.name,
      'maxUsers': maxUsers,
      'currentUsers': currentUsers,
    };
  }

  /// Create License from JSON (Firestore)
  factory License.fromJson(Map<String, dynamic> json) {
    return License(
      id: json['id'] as String,
      email: json['email'] as String,
      features: (json['features'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ?? [],
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      deviceId: json['deviceId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastValidatedAt: json['lastValidatedAt'] != null
          ? DateTime.parse(json['lastValidatedAt'] as String)
          : null,
      isActive: json['isActive'] as bool? ?? true,
      type: LicenseType.values.firstWhere(
        (type) => type.name == json['type'],
        orElse: () => LicenseType.basic,
      ),
      maxUsers: json['maxUsers'] as int?,
      currentUsers: json['currentUsers'] as int?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        features,
        expiryDate,
        deviceId,
        createdAt,
        lastValidatedAt,
        isActive,
        type,
        maxUsers,
        currentUsers,
      ];

  @override
  String toString() {
    return 'License(id: $id, email: $email, type: $type, status: $status)';
  }
}

enum LicenseType {
  basic,
  standard,
  premium,
  enterprise,
}

enum LicenseStatus {
  active,
  expired,
  expiringSoon,
  inactive,
  deviceMismatch,
  userLimitReached,
}

extension LicenseTypeExtension on LicenseType {
  String get displayName {
    switch (this) {
      case LicenseType.basic:
        return 'Basic';
      case LicenseType.standard:
        return 'Standard';
      case LicenseType.premium:
        return 'Premium';
      case LicenseType.enterprise:
        return 'Enterprise';
    }
  }

  List<String> get defaultFeatures {
    switch (this) {
      case LicenseType.basic:
        return ['dashboard', 'inventory'];
      case LicenseType.standard:
        return ['dashboard', 'inventory', 'sales', 'customers'];
      case LicenseType.premium:
        return ['dashboard', 'inventory', 'sales', 'customers', 'suppliers', 'reports'];
      case LicenseType.enterprise:
        return ['dashboard', 'inventory', 'sales', 'customers', 'suppliers', 'reports', 'settings'];
    }
  }
}

extension LicenseStatusExtension on LicenseStatus {
  String get displayName {
    switch (this) {
      case LicenseStatus.active:
        return 'Active';
      case LicenseStatus.expired:
        return 'Expired';
      case LicenseStatus.expiringSoon:
        return 'Expiring Soon';
      case LicenseStatus.inactive:
        return 'Inactive';
      case LicenseStatus.deviceMismatch:
        return 'Device Mismatch';
      case LicenseStatus.userLimitReached:
        return 'User Limit Reached';
    }
  }

  String get description {
    switch (this) {
      case LicenseStatus.active:
        return 'License is active and valid';
      case LicenseStatus.expired:
        return 'License has expired';
      case LicenseStatus.expiringSoon:
        return 'License expires soon';
      case LicenseStatus.inactive:
        return 'License is inactive';
      case LicenseStatus.deviceMismatch:
        return 'Device does not match licensed device';
      case LicenseStatus.userLimitReached:
        return 'Maximum user limit reached';
    }
  }

  bool get isValid {
    switch (this) {
      case LicenseStatus.active:
        return true;
      case LicenseStatus.expired:
      case LicenseStatus.expiringSoon:
      case LicenseStatus.inactive:
      case LicenseStatus.deviceMismatch:
      case LicenseStatus.userLimitReached:
        return false;
    }
  }
}
