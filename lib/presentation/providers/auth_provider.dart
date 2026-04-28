import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/check_feature_access_usecase.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../core/services/firebase_service_wrapper.dart';
import '../../core/services/hive_service.dart';
import '../../core/errors/exceptions.dart';

// Service providers
final firebaseServiceProvider = Provider<FirebaseServiceWrapper>((ref) {
  return FirebaseServiceWrapper.instance;
});

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService.instance;
});

// Repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  final hiveService = ref.watch(hiveServiceProvider);
  return AuthRepositoryImpl(
    firebaseService: firebaseService,
    hiveService: hiveService,
  );
});

// Use case providers
final signInUseCaseProvider = Provider<SignInUseCase>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return SignInUseCase(authRepository);
});

final signOutUseCaseProvider = Provider<SignOutUseCase>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return SignOutUseCase(authRepository);
});

final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return GetCurrentUserUseCase(authRepository);
});

final checkFeatureAccessUseCaseProvider = Provider<CheckFeatureAccessUseCase>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return CheckFeatureAccessUseCase(authRepository);
});

// Auth state provider
class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthState &&
        other.user == user &&
        other.isLoading == isLoading &&
        other.error == error &&
        other.isAuthenticated == isAuthenticated;
  }

  @override
  int get hashCode {
    return user.hashCode ^
        isLoading.hashCode ^
        error.hashCode ^
        isAuthenticated.hashCode;
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final SignInUseCase _signInUseCase;
  final SignOutUseCase _signOutUseCase;
  final CheckFeatureAccessUseCase _checkFeatureAccessUseCase;

  AuthNotifier({
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required SignInUseCase signInUseCase,
    required SignOutUseCase signOutUseCase,
    required CheckFeatureAccessUseCase checkFeatureAccessUseCase,
  })  : _getCurrentUserUseCase = getCurrentUserUseCase,
        _signInUseCase = signInUseCase,
        _signOutUseCase = signOutUseCase,
        _checkFeatureAccessUseCase = checkFeatureAccessUseCase,
        super(const AuthState()) {
    // Initialize auth state when notifier is created
    initialize();
  }

  /// Initialize auth state on app start
  Future<void> initialize() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _getCurrentUserUseCase();
      
      if (user != null) {
        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          user: null,
          isAuthenticated: false,
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Sign in with email and password
  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _signInUseCase(email, password);
      
      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
      );
    } on Failure catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred',
      );
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _signOutUseCase();
      
      state = const AuthState(
        user: null,
        isAuthenticated: false,
        isLoading: false,
      );
    } on Failure catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Sign out failed',
      );
    }
  }

  /// Refresh current user data
  Future<void> refreshUser() async {
    if (state.user == null) return;
    
    try {
      final user = await _getCurrentUserUseCase();
      
      if (user != null) {
        state = state.copyWith(user: user);
      }
    } catch (e) {
      // Don't update state on refresh error
    }
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Check if user has access to a feature
  bool hasFeatureAccess(String feature) {
    if (state.user == null) return false;
    return state.user!.hasAccess(feature);
  }

  /// Check if license is valid
  bool get isLicenseValid {
    if (state.user == null) return false;
    return !state.user!.isLicenseExpired;
  }

  /// Get days until license expires
  int get daysUntilExpiry {
    if (state.user == null) return 0;
    return state.user!.daysUntilExpiry;
  }

  /// Get available features
  List<String> get availableFeatures {
    if (state.user == null) return [];
    return state.user!.features;
  }
}

// Auth provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final getCurrentUserUseCase = ref.watch(getCurrentUserUseCaseProvider);
  final signInUseCase = ref.watch(signInUseCaseProvider);
  final signOutUseCase = ref.watch(signOutUseCaseProvider);
  final checkFeatureAccessUseCase = ref.watch(checkFeatureAccessUseCaseProvider);

  return AuthNotifier(
    getCurrentUserUseCase: getCurrentUserUseCase,
    signInUseCase: signInUseCase,
    signOutUseCase: signOutUseCase,
    checkFeatureAccessUseCase: checkFeatureAccessUseCase,
  );
});

// Feature access provider
final featureAccessProvider = Provider<FeatureAccessService>((ref) {
  final checkFeatureAccessUseCase = ref.watch(checkFeatureAccessUseCaseProvider);
  return FeatureAccessService(checkFeatureAccessUseCase);
});

class FeatureAccessService {
  final CheckFeatureAccessUseCase _checkFeatureAccessUseCase;

  FeatureAccessService(this._checkFeatureAccessUseCase);

  /// Check if user has access to a feature
  Future<bool> hasAccess(String feature) async {
    return await _checkFeatureAccessUseCase(feature);
  }

  /// Check access using cached data (sync)
  bool hasCachedAccess(String feature) {
    return _checkFeatureAccessUseCase.checkCachedAccess(feature);
  }

  /// Get all available features
  Future<List<String>> getAvailableFeatures() async {
    return await _checkFeatureAccessUseCase.getAvailableFeatures();
  }

  /// Get available features from cache
  List<String> getCachedFeatures() {
    return _checkFeatureAccessUseCase.getCachedFeatures();
  }

  /// Check if license is valid
  Future<bool> isLicenseValid() async {
    return await _checkFeatureAccessUseCase.isLicenseValid();
  }

  /// Check license validity from cache
  bool isCachedLicenseValid() {
    return _checkFeatureAccessUseCase.isCachedLicenseValid();
  }

  /// Get days until expiry
  Future<int> getDaysUntilExpiry() async {
    return await _checkFeatureAccessUseCase.getDaysUntilExpiry();
  }

  /// Get days until expiry from cache
  int getCachedDaysUntilExpiry() {
    return _checkFeatureAccessUseCase.getCachedDaysUntilExpiry();
  }
}
