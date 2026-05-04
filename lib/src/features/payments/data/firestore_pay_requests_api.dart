import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fair_share/src/features/payments/domain/pay_request_models.dart';

/// Firestore SDK boundary for pay request data.
/// Firestore path: groups/{groupId}/payRequests/{requestId}
///
/// Only this class may import cloud_firestore for pay request data.
class FirestorePayRequestsApi {
  final FirebaseFirestore _firestore;

  FirestorePayRequestsApi(this._firestore);

  CollectionReference<Map<String, dynamic>> _requests(String groupId) =>
      _firestore
          .collection('groups')
          .doc(groupId)
          .collection('payRequests');

  Future<void> createPayRequest({
    required String requestId,
    required String groupId,
    required String memberId,
    required int amountMinor,
    String? note,
  }) async {
    await _requests(groupId).doc(requestId).set({
      'id': requestId,
      'groupId': groupId,
      'requestedByMemberId': memberId,
      'amountMinor': amountMinor,
      'note': note,
      'status': 'pending',
      'createdAtUtc': DateTime.now().toUtc().toIso8601String(),
      'reviewedByMemberId': null,
      'reviewedAtUtc': null,
    });
  }

  Stream<List<PayRequestModel>> watchMyPayRequests(
      String groupId, String memberId) {
    return _requests(groupId)
        .where('requestedByMemberId', isEqualTo: memberId)
        .orderBy('createdAtUtc', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_docToModel).toList());
  }

  Stream<List<PayRequestModel>> watchPendingPayRequests(String groupId) {
    return _requests(groupId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAtUtc', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(_docToModel).toList());
  }

  Future<PayRequestModel?> fetchById(String groupId, String requestId) async {
    final doc = await _requests(groupId).doc(requestId).get();
    if (!doc.exists) return null;
    return _docToModel(doc);
  }

  /// Streams approved pay requests for a single member (member-scoped).
  Stream<List<PayRequestModel>> watchApprovedPayments(
      String groupId, String memberId) {
    return _requests(groupId)
        .where('requestedByMemberId', isEqualTo: memberId)
        .where('status', isEqualTo: 'approved')
        .orderBy('createdAtUtc', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_docToModel).toList());
  }

  /// Streams all approved pay requests in the group (admin-scoped).
  Stream<List<PayRequestModel>> watchAllApprovedPayments(String groupId) {
    return _requests(groupId)
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((snap) => snap.docs.map(_docToModel).toList());
  }

  Future<void> updateStatus({
    required String groupId,
    required String requestId,
    required PayRequestStatus status,
    required String reviewerMemberId,
  }) async {
    await _requests(groupId).doc(requestId).update({
      'status': _statusToString(status),
      'reviewedByMemberId': reviewerMemberId,
      'reviewedAtUtc': DateTime.now().toUtc().toIso8601String(),
    });
  }

  // ── Mappers ───────────────────────────────────────────────────────────────

  PayRequestModel _docToModel(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return PayRequestModel(
      id: data['id'] as String,
      groupId: data['groupId'] as String,
      requestedByMemberId: data['requestedByMemberId'] as String,
      amountMinor: (data['amountMinor'] as num).toInt(),
      note: data['note'] as String?,
      status: _statusFromString(data['status'] as String),
      createdAtUtc: DateTime.parse(data['createdAtUtc'] as String),
      reviewedByMemberId: data['reviewedByMemberId'] as String?,
      reviewedAtUtc: data['reviewedAtUtc'] != null
          ? DateTime.parse(data['reviewedAtUtc'] as String)
          : null,
    );
  }

  PayRequestStatus _statusFromString(String s) => switch (s) {
        'approved' => PayRequestStatus.approved,
        'rejected' => PayRequestStatus.rejected,
        _ => PayRequestStatus.pending,
      };

  String _statusToString(PayRequestStatus s) => switch (s) {
        PayRequestStatus.approved => 'approved',
        PayRequestStatus.rejected => 'rejected',
        PayRequestStatus.pending => 'pending',
      };
}
