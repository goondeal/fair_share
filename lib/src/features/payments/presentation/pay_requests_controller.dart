import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/di/app_providers.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';
import 'package:fair_share/src/features/payments/domain/pay_request_models.dart';
import 'package:fair_share/src/features/payments/domain/pay_request_use_cases.dart';
import 'package:fair_share/src/features/expenses/domain/apply_payment_event_use_case.dart';

// ── Providers ─────────────────────────────────────────────────────────────────

final payRequestUseCasesProvider = Provider<PayRequestUseCases>((ref) {
  return PayRequestUseCases(ref.watch(payRequestsRepositoryProvider));
});

final applyPaymentUseCaseProvider = Provider<ApplyPaymentEventUseCase>((ref) {
  return ref.watch(applyPaymentEventUseCaseProvider);
});

/// Streams the current member's pay requests for [groupId].
final myPayRequestsProvider =
    StreamProvider.family<List<PayRequestModel>, String>((ref, groupId) {
  final session = ref.watch(authSessionProvider).valueOrNull;
  final group = ref.watch(groupDetailsProvider).valueOrNull;
  if (session == null || group == null) return const Stream.empty();
  final match = group.members
      .where((m) => m.linkedUserId == session.user.id)
      .firstOrNull;
  final memberId = match?.id ?? '';
  if (memberId.isEmpty) return const Stream.empty();
  return ref
      .watch(payRequestUseCasesProvider)
      .watchMyPayRequests(groupId, memberId);
});

/// Streams pending pay requests for admins (all members).
final pendingPayRequestsProvider =
    StreamProvider.family<List<PayRequestModel>, String>((ref, groupId) {
  return ref
      .watch(payRequestUseCasesProvider)
      .watchPendingPayRequests(groupId);
});

final payRequestsControllerProvider =
    StateNotifierProvider<PayRequestsController, AsyncValue<void>>(
  (ref) => PayRequestsController(
    useCases: ref.watch(payRequestUseCasesProvider),
    applyUseCase: ref.watch(applyPaymentUseCaseProvider),
    ref: ref,
  ),
);

// ── Controller ────────────────────────────────────────────────────────────────

class PayRequestsController extends StateNotifier<AsyncValue<void>> {
  final PayRequestUseCases _useCases;
  final ApplyPaymentEventUseCase _applyUseCase;
  final Ref _ref;

  PayRequestsController({
    required PayRequestUseCases useCases,
    required ApplyPaymentEventUseCase applyUseCase,
    required Ref ref,
  })  : _useCases = useCases,
        _applyUseCase = applyUseCase,
        _ref = ref,
        super(const AsyncData(null));

  Future<void> createPayRequest({
    required String groupId,
    required int amountMinor,
    String? note,
  }) async {
    final session = _ref.read(authSessionProvider).valueOrNull;
    final group = _ref.read(groupDetailsProvider).valueOrNull;
    if (session == null || group == null) return;
    final match = group.members
        .where((m) => m.linkedUserId == session.user.id)
        .firstOrNull;
    final memberId = match?.id ?? '';
    if (memberId.isEmpty) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _useCases.createPayRequest(
          groupId: groupId,
          memberId: memberId,
          amountMinor: amountMinor,
          note: note,
        ));
  }

  Future<void> approvePayRequest({
    required String groupId,
    required String requestId,
  }) async {
    final session = _ref.read(authSessionProvider).valueOrNull;
    final group = _ref.read(groupDetailsProvider).valueOrNull;
    if (session == null || group == null) return;
    final match = group.members
        .where((m) => m.linkedUserId == session.user.id)
        .firstOrNull;
    final reviewerMemberId = match?.id ?? '';

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _useCases.approvePayRequest(
        groupId: groupId,
        requestId: requestId,
        reviewerMemberId: reviewerMemberId,
      );
      // Apply payment to totals only after approval (T083).
      await _applyUseCase.execute(
        groupId: groupId,
        requestId: requestId,
      );
    });
  }

  Future<void> rejectPayRequest({
    required String groupId,
    required String requestId,
  }) async {
    final session = _ref.read(authSessionProvider).valueOrNull;
    final group = _ref.read(groupDetailsProvider).valueOrNull;
    if (session == null || group == null) return;
    final match = group.members
        .where((m) => m.linkedUserId == session.user.id)
        .firstOrNull;
    final reviewerMemberId = match?.id ?? '';

    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _useCases.rejectPayRequest(
          groupId: groupId,
          requestId: requestId,
          reviewerMemberId: reviewerMemberId,
        ));
  }
}
