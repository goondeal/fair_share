import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fair_share/src/core/config/app_config.dart';
import 'package:fair_share/src/core/logging/logger.dart';
import 'package:fair_share/src/features/auth/data/firebase_auth_api.dart';
import 'package:fair_share/src/features/auth/data/firebase_auth_repository.dart';
import 'package:fair_share/src/features/auth/domain/auth_repository.dart';
import 'package:fair_share/src/features/auth/domain/auth_use_cases.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/groups/data/firestore_groups_api.dart';
import 'package:fair_share/src/features/groups/data/firestore_invitations_api.dart';
import 'package:fair_share/src/features/groups/data/firestore_groups_repository.dart';
import 'package:fair_share/src/features/groups/data/groups_repository_stub.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';
import 'package:fair_share/src/features/expenses/domain/expenses_repository.dart';
import 'package:fair_share/src/features/expenses/domain/shares_repository.dart';
import 'package:fair_share/src/features/expenses/domain/apply_payment_event_use_case.dart';
import 'package:fair_share/src/features/expenses/data/firestore_expenses_api.dart';
import 'package:fair_share/src/features/expenses/data/firestore_shares_api.dart';
import 'package:fair_share/src/features/expenses/data/firestore_expenses_repository.dart';
import 'package:fair_share/src/features/expenses/data/firestore_shares_repository.dart';
import 'package:fair_share/src/features/expenses/domain/persist_derived_outputs_use_case.dart';
import 'package:fair_share/src/features/payments/domain/pay_requests_repository.dart';
import 'package:fair_share/src/features/payments/domain/payments_repository.dart';
import 'package:fair_share/src/features/payments/data/firestore_pay_requests_api.dart';
import 'package:fair_share/src/features/payments/data/firestore_pay_requests_repository.dart';
import 'package:fair_share/src/features/payments/data/stripe_payments_api.dart';
import 'package:fair_share/src/features/payments/data/stripe_payments_repository.dart';

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.dev();
});

final loggerProvider = Provider<AppLogger>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.enableLogging ? AppLogger.debug() : AppLogger.noop();
});

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn();
});

final firebaseAuthApiProvider = Provider<FirebaseAuthApi>((ref) {
  return FirebaseAuthApi(
    ref.watch(firebaseAuthProvider),
    ref.watch(googleSignInProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository(ref.watch(firebaseAuthApiProvider));
});

final authUseCasesProvider = Provider<AuthUseCases>((ref) {
  return AuthUseCases(ref.watch(authRepositoryProvider));
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firestoreGroupsApiProvider = Provider<FirestoreGroupsApi>((ref) {
  return FirestoreGroupsApi(ref.watch(firestoreProvider));
});

final firestoreInvitationsApiProvider = Provider<FirestoreInvitationsApi>((ref) {
  return FirestoreInvitationsApi(ref.watch(firestoreProvider));
});

final groupsRepositoryProvider = Provider<GroupsRepository>((ref) {
  final auth = ref.watch(authSessionProvider);
  final userId = auth.valueOrNull?.user.id;
  if (userId == null) return GroupsRepositoryStub();
  return FirestoreGroupsRepository(
    groupsApi: ref.watch(firestoreGroupsApiProvider),
    invitationsApi: ref.watch(firestoreInvitationsApiProvider),
    currentUserId: userId,
  );
});

final firestoreExpensesApiProvider = Provider<FirestoreExpensesApi>((ref) {
  return FirestoreExpensesApi(ref.watch(firestoreProvider));
});

final firestoreSharesApiProvider = Provider<FirestoreSharesApi>((ref) {
  return FirestoreSharesApi(ref.watch(firestoreProvider));
});

final expensesRepositoryProvider = Provider<ExpensesRepository>((ref) {
  final auth = ref.watch(authSessionProvider);
  final memberId = auth.valueOrNull?.user.id ?? '';
  return FirestoreExpensesRepository(
    api: ref.watch(firestoreExpensesApiProvider),
    currentMemberId: memberId,
  );
});

final sharesRepositoryProvider = Provider<SharesRepository>((ref) {
  return FirestoreSharesRepository(
    api: ref.watch(firestoreSharesApiProvider),
  );
});

final persistDerivedOutputsUseCaseProvider =
    Provider<PersistDerivedOutputsUseCase>((ref) {
  return PersistDerivedOutputsUseCase(
    expensesApi: ref.watch(firestoreExpensesApiProvider),
    sharesApi: ref.watch(firestoreSharesApiProvider),
  );
});

final firestorePayRequestsApiProvider =
    Provider<FirestorePayRequestsApi>((ref) {
  return FirestorePayRequestsApi(ref.watch(firestoreProvider));
});

final firestorePayRequestsRepositoryProvider =
    Provider<FirestorePayRequestsRepository>((ref) {
  return FirestorePayRequestsRepository(
    api: ref.watch(firestorePayRequestsApiProvider),
  );
});

final payRequestsRepositoryProvider = Provider<PayRequestsRepository>((ref) {
  return ref.watch(firestorePayRequestsRepositoryProvider);
});

final applyPaymentEventUseCaseProvider =
    Provider<ApplyPaymentEventUseCase>((ref) {
  return ApplyPaymentEventUseCase(
    payRequestsRepo: ref.watch(firestorePayRequestsRepositoryProvider),
    sharesApi: ref.watch(firestoreSharesApiProvider),
  );
});


final paymentsRepositoryProvider = Provider<PaymentsRepository>((ref) {
  return StripePaymentsRepository(
    api: ref.watch(stripePaymentsApiProvider),
  );
});
