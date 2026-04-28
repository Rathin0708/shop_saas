import 'firebase_service_wrapper.dart';
import 'hive_service.dart';

class AppInitializer {
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialize Hive first (for local storage)
      await HiveService.instance.initialize();
      
      // Initialize Firebase (wrapper will choose appropriate service)
      await FirebaseServiceWrapper.instance.initialize();
      
      _isInitialized = true;
    } catch (e) {
      _isInitialized = false;
      rethrow;
    }
  }

  static bool get isInitialized => _isInitialized;
}
