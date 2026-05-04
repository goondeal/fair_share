import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fair_share/src/features/groups/domain/group_models.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Firestore API adapter for group + member data.
/// Only this class is allowed to import cloud_firestore for group data.
class FirestoreGroupsApi {
  final FirebaseFirestore _firestore;

  FirestoreGroupsApi(this._firestore);

  // ── Collection paths ─────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> get _groups =>
      _firestore.collection('groups');

  CollectionReference<Map<String, dynamic>> _members(String groupId) =>
      _groups.doc(groupId).collection('members');

  // ── Group CRUD ───────────────────────────────────────────────

  Stream<List<GroupSummary>> watchGroupsForUser(String userId) {
    return _groups
        .where('memberIds', arrayContains: userId)
        .snapshots()
        .map((snap) => snap.docs.map(_docToSummary).toList());
  }

  /// Creates a group document and the creator's member document atomically.
  Future<GroupSummary> createGroup({
    required String groupId,
    required String name,
    required String currencyCode,
    required String createdByUserId,
    required DateTime createdAtUtc,
  }) async {
    final batch = _firestore.batch();

    final groupRef = _groups.doc(groupId);
    batch.set(groupRef, {
      'id': groupId,
      'name': name,
      'currencyCode': currencyCode,
      'createdByUserId': createdByUserId,
      'createdAtUtc': createdAtUtc.toIso8601String(),
      'memberIds': [createdByUserId],
    });

    final memberRef = _members(groupId).doc(createdByUserId);
    batch.set(memberRef, {
      'id': createdByUserId,
      'groupId': groupId,
      'displayName': '',
      'linkedUserId': createdByUserId,
      'role': 'superAdmin',
      'weight': 1,
      'createdAtUtc': createdAtUtc.toIso8601String(),
    });

    await batch.commit();
    return GroupSummary(id: groupId, name: name, currencyCode: currencyCode);
  }

  Stream<GroupDetails> watchGroup(String groupId) {
    final groupStream = _groups.doc(groupId).snapshots();

    return groupStream.asyncMap((groupSnap) async {
      if (!groupSnap.exists) {
        throw StateError('Group $groupId not found');
      }
      final data = groupSnap.data()!;
      final membersSnap = await _members(groupId).get();
      final members = membersSnap.docs.map(_docToMember).toList();
      return GroupDetails(
        id: groupId,
        name: data['name'] as String,
        currencyCode: data['currencyCode'] as String,
        members: members,
      );
    });
  }

  Future<void> addMemberByContact({
    required String groupId,
    required String memberId,
    required String displayName,
    required String? linkedUserId,
    required int weight,
  }) async {
    final batch = _firestore.batch();
    final memberRef = _members(groupId).doc(memberId);
    batch.set(memberRef, {
      'id': memberId,
      'groupId': groupId,
      'displayName': displayName,
      'linkedUserId': linkedUserId,
      'role': 'member',
      'weight': weight,
      'createdAtUtc': DateTime.now().toUtc().toIso8601String(),
    });
    if (linkedUserId != null) {
      batch.update(_groups.doc(groupId), {
        'memberIds': FieldValue.arrayUnion([linkedUserId]),
      });
    }
    await batch.commit();
  }

  Future<void> addMemberAnonymous({
    required String groupId,
    required String memberId,
    required String displayName,
    required int weight,
  }) async {
    await _members(groupId).doc(memberId).set({
      'id': memberId,
      'groupId': groupId,
      'displayName': displayName,
      'linkedUserId': null,
      'role': 'member',
      'weight': weight,
      'createdAtUtc': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> setMemberRole(
    String groupId,
    String memberId,
    GroupRole role,
  ) async {
    await _members(groupId).doc(memberId).update({'role': _roleToString(role)});
  }

  Future<void> setMemberWeight(
    String groupId,
    String memberId,
    int weight,
  ) async {
    await _members(groupId).doc(memberId).update({'weight': weight});
  }

  // ── Mappers ──────────────────────────────────────────────────

  GroupSummary _docToSummary(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return GroupSummary(
      id: doc.id,
      name: data['name'] as String,
      currencyCode: data['currencyCode'] as String,
    );
  }

  GroupMemberModel _docToMember(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return GroupMemberModel(
      id: doc.id,
      groupId: data['groupId'] as String,
      displayName: data['displayName'] as String,
      linkedUserId: data['linkedUserId'] as String?,
      role: _roleFromString(data['role'] as String),
      weight: (data['weight'] as num?)?.toInt() ?? 1,
      createdAtUtc: DateTime.parse(data['createdAtUtc'] as String),
    );
  }

  String _roleToString(GroupRole role) => switch (role) {
        GroupRole.superAdmin => 'superAdmin',
        GroupRole.admin => 'admin',
        GroupRole.member => 'member',
      };

  GroupRole _roleFromString(String value) => switch (value) {
        'superAdmin' => GroupRole.superAdmin,
        'admin' => GroupRole.admin,
        _ => GroupRole.member,
      };
}
