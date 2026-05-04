import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fair_share/src/features/expenses/domain/share_models.dart';

/// Firestore SDK boundary for derived share and totals data.
///
/// Firestore paths:
///   groups/{groupId}/memberShares/{memberId_itemId}
///   groups/{groupId}/memberTotals/{memberId}
///
/// Only this class may import cloud_firestore for derived share data.
class FirestoreSharesApi {
  final FirebaseFirestore _firestore;

  FirestoreSharesApi(this._firestore);

  CollectionReference<Map<String, dynamic>> _shares(String groupId) =>
      _firestore.collection('groups').doc(groupId).collection('memberShares');

  CollectionReference<Map<String, dynamic>> _totals(String groupId) =>
      _firestore.collection('groups').doc(groupId).collection('memberTotals');

  // ── Reads ─────────────────────────────────────────────────────────────────

  Stream<List<MemberShare>> watchMyShares(String groupId, String memberId) {
    return _shares(groupId)
        .where('memberId', isEqualTo: memberId)
        .snapshots()
        .map((snap) => snap.docs.map(_docToShare).toList());
  }

  Stream<MemberTotals> watchMyTotals(String groupId, String memberId) {
    return _totals(groupId).doc(memberId).snapshots().map((doc) {
      if (!doc.exists) {
        return MemberTotals(
          groupId: groupId,
          memberId: memberId,
          totalOwedMinor: 0,
          totalPaidMinor: 0,
          amountLeftMinor: 0,
        );
      }
      return _docToTotals(doc);
    });
  }

  Stream<AdminBreakdown> watchAdminBreakdown(String groupId) {
    return _totals(groupId).snapshots().map((snap) {
      final map = {
        for (final doc in snap.docs) doc.id: _docToTotals(doc),
      };
      return AdminBreakdown(totalsByMemberId: map);
    });
  }

  /// Fetch current totals for a member (for read-modify-write during payment).
  Future<MemberTotals?> fetchTotals(String groupId, String memberId) async {
    final doc = await _totals(groupId).doc(memberId).get();
    if (!doc.exists) return null;
    return _docToTotals(doc);
  }

  // ── Writes ────────────────────────────────────────────────────────────────

  /// Atomically persist all shares and totals for a group recomputation.
  Future<void> persistDerivedOutputs({
    required String groupId,
    required List<MemberShare> shares,
    required List<MemberTotals> totals,
  }) async {
    // Firestore batched writes are limited to 500 ops; for MVP group sizes
    // this is sufficient.
    final batch = _firestore.batch();

    // Overwrite all shares.
    for (final share in shares) {
      final docId = '${share.memberId}_${share.itemId}';
      batch.set(_shares(groupId).doc(docId), {
        'groupId': groupId,
        'memberId': share.memberId,
        'itemId': share.itemId,
        'amountMinor': share.amountMinor,
      });
    }

    // Overwrite all totals.
    for (final total in totals) {
      batch.set(_totals(groupId).doc(total.memberId), {
        'groupId': groupId,
        'memberId': total.memberId,
        'totalOwedMinor': total.totalOwedMinor,
        'totalPaidMinor': total.totalPaidMinor,
        'amountLeftMinor': total.amountLeftMinor,
      });
    }

    await batch.commit();
  }

  /// Increment totalPaidMinor for a member (called after payment approval).
  Future<void> applyPayment({
    required String groupId,
    required String memberId,
    required int amountMinor,
  }) async {
    final ref = _totals(groupId).doc(memberId);
    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final current = snap.exists
          ? _docToTotals(snap)
          : MemberTotals(
              groupId: groupId,
              memberId: memberId,
              totalOwedMinor: 0,
              totalPaidMinor: 0,
              amountLeftMinor: 0,
            );
      final updated = current.copyWith(
        totalPaidMinor: current.totalPaidMinor + amountMinor,
      );
      tx.set(ref, {
        'groupId': groupId,
        'memberId': memberId,
        'totalOwedMinor': updated.totalOwedMinor,
        'totalPaidMinor': updated.totalPaidMinor,
        'amountLeftMinor': updated.amountLeftMinor,
      });
    });
  }

  // ── Mappers ───────────────────────────────────────────────────────────────

  MemberShare _docToShare(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return MemberShare(
      groupId: data['groupId'] as String,
      memberId: data['memberId'] as String,
      itemId: data['itemId'] as String,
      amountMinor: (data['amountMinor'] as num).toInt(),
    );
  }

  MemberTotals _docToTotals(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return MemberTotals(
      groupId: data['groupId'] as String,
      memberId: data['memberId'] as String,
      totalOwedMinor: (data['totalOwedMinor'] as num).toInt(),
      totalPaidMinor: (data['totalPaidMinor'] as num).toInt(),
      amountLeftMinor: (data['amountLeftMinor'] as num).toInt(),
    );
  }
}
