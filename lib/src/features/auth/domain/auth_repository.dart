import 'package:fair_share/src/features/auth/domain/auth_models.dart';

abstract class AuthRepository {
  Future<void> signUpWithEmail(String email, String password);
  Future<void> signInWithEmail(String email, String password);
  Future<void> signInWithPhone(String phone);
  Future<void> signInWithGoogle();
  Future<void> signOut();

  Stream<AuthSession?> watchAuthState();
}
