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
}
