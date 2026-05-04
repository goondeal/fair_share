import 'package:fair_share/src/features/groups/domain/group_models.dart';

abstract class GroupsRepository {
  Stream<List<GroupSummary>> watchMyGroups(String userId);
  Future<GroupSummary> createGroup(String name, String currencyCode);
  Stream<GroupDetails> watchGroup(String groupId, ViewerContext viewer);
  Future<void> addMemberByContact(
    String groupId,
    String emailOrPhone,
    MemberAddMode mode,
  );
  Future<void> addMemberAnonymous(String groupId, String displayName);
  Future<void> setMemberRole(String groupId, String memberId, GroupRole role);
  Future<void> setMemberWeight(String groupId, String memberId, int weight);
}

class GroupSummary {
  final String id;
  final String name;
  final String currencyCode;

  const GroupSummary({
    required this.id,
    required this.name,
    required this.currencyCode,
  });
}

class GroupDetails {
  final String id;
  final String name;
  final String currencyCode;
  final List<GroupMemberModel> members;

  const GroupDetails({
    required this.id,
    required this.name,
    required this.currencyCode,
    this.members = const [],
  });
}

class ViewerContext {
  final String memberId;
  final GroupRole role;

  const ViewerContext({
    required this.memberId,
    required this.role,
  });
}

enum GroupRole { superAdmin, admin, member }

enum MemberAddMode { direct, invite }
