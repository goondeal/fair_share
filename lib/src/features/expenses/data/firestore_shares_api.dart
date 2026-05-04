import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fair_share/src/features/expenses/domain/share_models.dart';

/// Firestore SDK boundary for member share data.
///
/// Firestore path: groups/{groupId}/memberShares/{memberId_itemId}
///
/// memberTotals are NOT stored in Firestore — they are derived client-side
/// from memberShares + approved payRequests.
///
/// Only this class may import cloud_firestore for share data.
class FirestoreSharesApi {
  final FirebaseFirestore _firestore;

  FirestoreSharesApi(this._firestore);

  CollectionReference<Map<String, dynamic>> _shares(String groupId) =>
      _firestore.collection('groups').doc(groupId).collection('memberShares');

  // ── Reads ─────────────────────────────────────────────────────────────────

  /// Streams shares for a single member (member-scoped read).
  Stream<List<MemberShare>> watchMyShares(String groupId, String memberId) {
    return _shares(groupId)
        .where('memberId', isEqualTo: memberId)
        .snapshots()
        .map((snap) => snap.docs.map(_docToShare).toList());
  }

  /// Streams all shares in a group (admin-scoped read).
  Stream<List<MemberShare>> watchAllMemberShares(String groupId) {
    return _shares(groupId)
        .snapshots()
        .map((snap) => snap.docs.map(_docToShare).toList());
  }

  // ── Writes ────────────────────────────────────────────────────────────────

  /// Atomically persist all shares for a group recomputation.
  /// No totals are written — they are derived on the client.
  Future<void> persistShares({
    required String groupId,
    required List<MemberShare> shares,
  }) async {
    final batch = _firestore.batch();
    for (final share in shares) {
      final docId = '${share.memberId}_${share.itemId}';
      batch.set(_shares(groupId).doc(docId), {
        'groupId': groupId,
        'memberId': share.memberId,
        'itemId': share.itemId,
        'amountMinor': share.amountMinor,
      });
    }
    await batch.commit();
  }

  // ── Mapper ────────────────────────────────────────────────────────────────

  MemberShare _docToShare(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return MemberShare(
      groupId: data['groupId'] as String,
      memberId: data['memberId'] as String,
      itemId: data['itemId'] as String,
      amountMinor: (data['amountMinor'] as num).toInt(),
    );
  }
}
