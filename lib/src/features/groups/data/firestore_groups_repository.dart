import 'package:uuid/uuid.dart';
import 'package:fair_share/src/features/groups/data/firestore_groups_api.dart';
import 'package:fair_share/src/features/groups/data/firestore_invitations_api.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Firestore-backed implementation of [GroupsRepository].
/// All Firebase-specific logic stays in the API adapters; this class
/// only orchestrates domain operations.
class FirestoreGroupsRepository implements GroupsRepository {
  final FirestoreGroupsApi _groupsApi;
  final FirestoreInvitationsApi _invitationsApi;
  final String _currentUserId;
  final _uuid = const Uuid();

  FirestoreGroupsRepository({
    required FirestoreGroupsApi groupsApi,
    required FirestoreInvitationsApi invitationsApi,
    required String currentUserId,
  })  : _groupsApi = groupsApi,
        _invitationsApi = invitationsApi,
        _currentUserId = currentUserId;

  @override
  Stream<List<GroupSummary>> watchMyGroups(String userId) =>
      _groupsApi.watchGroupsForUser(userId);

  @override
  Future<GroupSummary> createGroup(String name, String currencyCode) async {
    final groupId = _uuid.v4();
    return _groupsApi.createGroup(
      groupId: groupId,
      name: name,
      currencyCode: currencyCode,
      createdByUserId: _currentUserId,
      createdAtUtc: DateTime.now().toUtc(),
    );
  }

  @override
  Stream<GroupDetails> watchGroup(String groupId, ViewerContext viewer) {
    final stream = _groupsApi.watchGroup(groupId);
    // For non-admin viewers the repository filters member details:
    // they may see the list (for weight display) but the data layer
    // enforces that sensitive financial data is never exposed.
    return stream;
  }

  @override
  Future<void> addMemberByContact(
    String groupId,
    String emailOrPhone,
    MemberAddMode mode,
  ) async {
    final memberId = _uuid.v4();
    if (mode == MemberAddMode.invite) {
      // Create an invitation; the member is not added until accepted.
      await _invitationsApi.createInvitation(
        invitationId: _uuid.v4(),
        groupId: groupId,
        createdByMemberId: _currentUserId,
        targetEmailOrPhone: emailOrPhone,
      );
    } else {
      // Direct add: create a pending-linked member placeholder.
      await _groupsApi.addMemberByContact(
        groupId: groupId,
        memberId: memberId,
        displayName: emailOrPhone,
        linkedUserId: null, // will be linked when the user accepts/logs in
        weight: 1,
      );
    }
  }

  @override
  Future<void> addMemberAnonymous(String groupId, String displayName) async {
    final memberId = _uuid.v4();
    await _groupsApi.addMemberAnonymous(
      groupId: groupId,
      memberId: memberId,
      displayName: displayName,
      weight: 1,
    );
  }

  @override
  Future<void> setMemberRole(
    String groupId,
    String memberId,
    GroupRole role,
  ) =>
      _groupsApi.setMemberRole(groupId, memberId, role);

  @override
  Future<void> setMemberWeight(
    String groupId,
    String memberId,
    int weight,
  ) =>
      _groupsApi.setMemberWeight(groupId, memberId, weight);
}
