import 'package:uuid/uuid.dart';
import 'package:fair_share/src/features/payments/data/firestore_pay_requests_api.dart';
import 'package:fair_share/src/features/payments/domain/pay_requests_repository.dart';

/// Firestore-backed implementation of [PayRequestsRepository].
/// All Firestore SDK calls are delegated to [FirestorePayRequestsApi].
class FirestorePayRequestsRepository implements PayRequestsRepository {
  final FirestorePayRequestsApi _api;
  final _uuid = const Uuid();

  FirestorePayRequestsRepository({required FirestorePayRequestsApi api})
      : _api = api;

  @override
  Future<void> createPayRequest({
    required String groupId,
    required String memberId,
    required int amountMinor,
    String? note,
  }) async {
    final id = _uuid.v4();
    await _api.createPayRequest(
      requestId: id,
      groupId: groupId,
      memberId: memberId,
      amountMinor: amountMinor,
      note: note,
    );
  }

  @override
  Stream<List<PayRequestModel>> watchMyPayRequests(
          String groupId, String memberId) =>
      _api.watchMyPayRequests(groupId, memberId);

  @override
  Stream<List<PayRequestModel>> watchPendingPayRequests(String groupId) =>
      _api.watchPendingPayRequests(groupId);

  @override
  Future<void> approvePayRequest({
    required String groupId,
    required String requestId,
    required String reviewerMemberId,
  }) async {
    await _api.updateStatus(
      groupId: groupId,
      requestId: requestId,
      status: PayRequestStatus.approved,
      reviewerMemberId: reviewerMemberId,
    );
  }

  @override
  Future<void> rejectPayRequest({
    required String groupId,
    required String requestId,
    required String reviewerMemberId,
  }) async {
    await _api.updateStatus(
      groupId: groupId,
      requestId: requestId,
      status: PayRequestStatus.rejected,
      reviewerMemberId: reviewerMemberId,
    );
  }

  /// Fetch a single pay request by id (used by [ApplyPaymentEventUseCase]).
  Future<PayRequestModel?> fetchById(String groupId, String requestId) =>
      _api.fetchById(groupId, requestId);

  @override
  Stream<List<PayRequestModel>> watchApprovedPayments(
          String groupId, String memberId) =>
      _api.watchApprovedPayments(groupId, memberId);

  @override
  Stream<List<PayRequestModel>> watchAllApprovedPayments(String groupId) =>
      _api.watchAllApprovedPayments(groupId);
}
