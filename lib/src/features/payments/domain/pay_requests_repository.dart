import 'package:fair_share/src/features/payments/domain/pay_request_models.dart';

export 'package:fair_share/src/features/payments/domain/pay_request_models.dart';

abstract class PayRequestsRepository {
  Future<void> createPayRequest({
    required String groupId,
    required String memberId,
    required int amountMinor,
    String? note,
  });
  Stream<List<PayRequestModel>> watchMyPayRequests(
      String groupId, String memberId);
  Stream<List<PayRequestModel>> watchPendingPayRequests(String groupId);
  Future<void> approvePayRequest({
    required String groupId,
    required String requestId,
    required String reviewerMemberId,
  });
  Future<void> rejectPayRequest({
    required String groupId,
    required String requestId,
    required String reviewerMemberId,
  });

  /// Streams approved pay requests for a single member (used to derive totals).
  Stream<List<PayRequestModel>> watchApprovedPayments(
      String groupId, String memberId);

  /// Streams all approved pay requests in the group (admin aggregate view).
  Stream<List<PayRequestModel>> watchAllApprovedPayments(String groupId);
}
