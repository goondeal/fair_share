import 'package:fair_share/src/features/auth/data/firebase_auth_api.dart';
import 'package:fair_share/src/features/auth/domain/auth_models.dart';
import 'package:fair_share/src/features/auth/domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuthApi _api;

  const FirebaseAuthRepository(this._api);

  @override
  Future<void> signInWithEmail(String email, String password) async {
    await _api.signInWithEmail(email, password);
  }

  @override
  Future<void> signInWithGoogle() async {
    await _api.signInWithGoogle();
  }

  @override
  Future<void> signInWithPhone(String phone) async {
    await _api.requestPhoneVerification(phone);
  }

  @override
  Future<void> signOut() async {
    await _api.signOut();
  }

  @override
  Future<void> signUpWithEmail(String email, String password) async {
    await _api.createUserWithEmail(email, password);
  }

  @override
  Stream<AuthSession?> watchAuthState() {
    return _api.authStateChanges().map((user) {
      if (user == null) {
        return null;
      }

      return AuthSession(
        user: AuthUser(
          id: user.uid,
          email: user.email,
          phone: user.phoneNumber,
          displayName: user.displayName,
        ),
      );
    });
  }
}
