import 'package:fair_share/src/features/auth/domain/auth_models.dart';
import 'package:fair_share/src/features/auth/domain/auth_repository.dart';

class AuthUseCases {
  final AuthRepository _repository;

  const AuthUseCases(this._repository);

  Future<void> signUpWithEmail(String email, String password) {
    return _repository.signUpWithEmail(email, password);
  }

  Future<void> signInWithEmail(String email, String password) {
    return _repository.signInWithEmail(email, password);
  }

  Future<void> signInWithPhone(String phone) {
    return _repository.signInWithPhone(phone);
  }

  Future<void> signInWithGoogle() {
    return _repository.signInWithGoogle();
  }

  Future<void> signOut() {
    return _repository.signOut();
  }

  Stream<AuthSession?> watchAuthState() {
    return _repository.watchAuthState();
  }
}
