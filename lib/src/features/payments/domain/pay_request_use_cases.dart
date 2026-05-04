import 'package:fair_share/src/features/payments/domain/pay_requests_repository.dart';

/// Domain validation + delegation for pay request lifecycle operations.
///
/// Invariant: totals are NOT updated here — that occurs only after admin
/// approval via [ApplyPaymentEventUseCase] (T083).
class PayRequestUseCases {
  final PayRequestsRepository _repository;

  const PayRequestUseCases(this._repository);

  /// Create a pay request. [amountMinor] must be positive.
  Future<void> createPayRequest({
    required String groupId,
    required String memberId,
    required int amountMinor,
    String? note,
  }) {
    if (amountMinor <= 0) {
      throw ArgumentError('amountMinor must be > 0');
    }
    return _repository.createPayRequest(
      groupId: groupId,
      memberId: memberId,
      amountMinor: amountMinor,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
    );
  }

  /// Stream of the current member's own pay requests (all statuses).
  Stream<List<PayRequestModel>> watchMyPayRequests(
          String groupId, String memberId) =>
      _repository.watchMyPayRequests(groupId, memberId);

  /// Stream of pending pay requests visible to admins.
  Stream<List<PayRequestModel>> watchPendingPayRequests(String groupId) =>
      _repository.watchPendingPayRequests(groupId);

  /// Approve a pay request. Caller must be admin (enforced by Firestore rules).
  Future<void> approvePayRequest({
    required String groupId,
    required String requestId,
    required String reviewerMemberId,
  }) =>
      _repository.approvePayRequest(
        groupId: groupId,
        requestId: requestId,
        reviewerMemberId: reviewerMemberId,
      );

  /// Reject a pay request. Caller must be admin.
  Future<void> rejectPayRequest({
    required String groupId,
    required String requestId,
    required String reviewerMemberId,
  }) =>
      _repository.rejectPayRequest(
        groupId: groupId,
        requestId: requestId,
        reviewerMemberId: reviewerMemberId,
      );
}
