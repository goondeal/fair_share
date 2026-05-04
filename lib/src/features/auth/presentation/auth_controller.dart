import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/di/app_providers.dart';
import 'package:fair_share/src/features/auth/domain/auth_models.dart';

final authSessionProvider = StreamProvider<AuthSession?>((ref) {
  final useCases = ref.watch(authUseCasesProvider);
  return useCases.watchAuthState();
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  AuthController(this._ref) : super(const AsyncData(null));

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _ref.read(authUseCasesProvider).signInWithEmail(email, password),
    );
  }

  Future<void> signUpWithEmail(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _ref.read(authUseCasesProvider).signUpWithEmail(email, password),
    );
  }

  Future<void> signInWithPhone(String phone) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _ref.read(authUseCasesProvider).signInWithPhone(phone),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _ref.read(authUseCasesProvider).signInWithGoogle(),
    );
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _ref.read(authUseCasesProvider).signOut(),
    );
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref);
});
