import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fair_share/src/features/groups/domain/invitation_models.dart';

/// Firestore API adapter for group invitations.
/// Only this class may import cloud_firestore for invitation data.
class FirestoreInvitationsApi {
  final FirebaseFirestore _firestore;

  FirestoreInvitationsApi(this._firestore);

  CollectionReference<Map<String, dynamic>> _invitations(String groupId) =>
      _firestore.collection('groups').doc(groupId).collection('invitations');

  Future<InvitationModel> createInvitation({
    required String invitationId,
    required String groupId,
    required String createdByMemberId,
    required String targetEmailOrPhone,
  }) async {
    final now = DateTime.now().toUtc();
    final data = {
      'id': invitationId,
      'groupId': groupId,
      'createdByMemberId': createdByMemberId,
      'targetEmailOrPhone': targetEmailOrPhone,
      'status': 'pending',
      'createdAtUtc': now.toIso8601String(),
      'resolvedAtUtc': null,
      'resolvedByUserId': null,
    };
    await _invitations(groupId).doc(invitationId).set(data);
    return InvitationModel(
      id: invitationId,
      groupId: groupId,
      createdByMemberId: createdByMemberId,
      targetEmailOrPhone: targetEmailOrPhone,
      status: InvitationStatus.pending,
      createdAtUtc: now,
    );
  }

  Future<void> resolveInvitation({
    required String groupId,
    required String invitationId,
    required InvitationStatus status,
    required String resolvedByUserId,
  }) async {
    final now = DateTime.now().toUtc();
    await _invitations(groupId).doc(invitationId).update({
      'status': _statusToString(status),
      'resolvedAtUtc': now.toIso8601String(),
      'resolvedByUserId': resolvedByUserId,
    });
  }

  Stream<List<InvitationModel>> watchPendingInvitations(String groupId) {
    return _invitations(groupId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => _docToInvitation(doc))
              .toList(),
        );
  }

  // ── Mappers ──────────────────────────────────────────────────

  InvitationModel _docToInvitation(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return InvitationModel(
      id: doc.id,
      groupId: data['groupId'] as String,
      createdByMemberId: data['createdByMemberId'] as String,
      targetEmailOrPhone: data['targetEmailOrPhone'] as String,
      status: _statusFromString(data['status'] as String),
      createdAtUtc: DateTime.parse(data['createdAtUtc'] as String),
      resolvedAtUtc: data['resolvedAtUtc'] != null
          ? DateTime.parse(data['resolvedAtUtc'] as String)
          : null,
      resolvedByUserId: data['resolvedByUserId'] as String?,
    );
  }

  String _statusToString(InvitationStatus status) => switch (status) {
        InvitationStatus.pending => 'pending',
        InvitationStatus.accepted => 'accepted',
        InvitationStatus.declined => 'declined',
        InvitationStatus.expired => 'expired',
      };

  InvitationStatus _statusFromString(String value) => switch (value) {
        'accepted' => InvitationStatus.accepted,
        'declined' => InvitationStatus.declined,
        'expired' => InvitationStatus.expired,
        _ => InvitationStatus.pending,
      };
}
