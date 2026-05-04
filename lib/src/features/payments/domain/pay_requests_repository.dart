abstract class PayRequestsRepository {
  Future<void> createPayRequest(
    String groupId,
    String memberId,
    int amountMinor,
    String? note,
  );
  Stream<List<PayRequest>> watchMyPayRequests(String groupId, String memberId);
  Stream<List<PayRequest>> watchPendingPayRequests(String groupId);
  Future<void> approvePayRequest(String groupId, String requestId);
  Future<void> rejectPayRequest(String groupId, String requestId, String? reason);
}

class PayRequest {
  final String id;
  final String memberId;
  final int amountMinor;
  final String status;
  final String? note;

  const PayRequest({
    required this.id,
    required this.memberId,
    required this.amountMinor,
    required this.status,
    this.note,
  });
}
