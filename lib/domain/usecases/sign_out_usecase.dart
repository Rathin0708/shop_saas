import '../repositories/auth_repository.dart';
import '../../core/errors/exceptions.dart';

class SignOutUseCase {
  final AuthRepository _authRepository;

  SignOutUseCase(this._authRepository);

  /// Sign out current user
  Future<void> call() async {
    try {
      await _authRepository.signOut();
    } on AuthenticationFailure catch (e) {
      throw e;
    } catch (e) {
      throw AuthenticationFailure('Sign out failed: ${e.toString()}');
    }
  }
}
