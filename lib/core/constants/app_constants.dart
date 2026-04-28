class AppConstants {
  // App Info
  static const String appName = 'Shop Management System';
  static const String appVersion = '1.0.0';
  
  // Hive Box Names
  static const String userBox = 'user_box';
  static const String licenseBox = 'license_box';
  static const String settingsBox = 'settings_box';
  
  // Hive Keys
  static const String userEmailKey = 'user_email';
  static const String userFeaturesKey = 'user_features';
  static const String licenseExpiryKey = 'license_expiry';
  static const String deviceIdKey = 'device_id';
  static const String isLoggedInKey = 'is_logged_in';
  
  // Firestore Collections
  static const String shopsCollection = 'shops';
  
  // Feature Names
  static const String featureDashboard = 'dashboard';
  static const String featureInventory = 'inventory';
  static const String featureSales = 'sales';
  static const String featureReports = 'reports';
  static const String featureSettings = 'settings';
  static const String featureCustomers = 'customers';
  static const String featureSuppliers = 'suppliers';
  
  // Encryption Key (for demo - in production, use secure key management)
  static const String encryptionKey = 'your_secure_encryption_key_here';
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardRadius = 12.0;
  static const double buttonRadius = 8.0;
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxLoginAttempts = 3;
  
  // Cache Duration
  static const Duration cacheDuration = Duration(hours: 24);
  static const Duration sessionTimeout = Duration(hours: 12);
}
