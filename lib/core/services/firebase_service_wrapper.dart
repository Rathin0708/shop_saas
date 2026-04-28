import 'platform_firebase_service.dart';

/// Simple wrapper that uses the platform-specific Firebase service
class FirebaseServiceWrapper {
  static FirebaseServiceWrapper? _instance;
  static FirebaseServiceWrapper get instance => _instance ??= FirebaseServiceWrapper._();
  
  FirebaseServiceWrapper._();
  
  final PlatformFirebaseService _service = PlatformFirebaseService.instance;
  
  Future<void> initialize() async {
    await _service.initialize();
  }
  
  bool get isUserAuthenticated => _service.isUserAuthenticated;
  
  String? get currentUserEmail => _service.currentUserEmail;
  
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    await _service.signInWithEmailAndPassword(email, password);
  }
  
  Future<void> signOut() async {
    await _service.signOut();
  }
  
  Future<Map<String, dynamic>> getShopData(String email) async {
    return await _service.getShopData(email);
  }
}
