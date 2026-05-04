import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Full group with members — returned to admin and member viewers.
/// Admin sees all [members]; member viewers see a filtered version
/// (enforced by the repository layer, not in this model).
class GroupModel {
  final String id;
  final String name;
  final String currencyCode;
  final String createdByUserId;
  final DateTime createdAtUtc;
  final List<GroupMemberModel> members;

  const GroupModel({
    required this.id,
    required this.name,
    required this.currencyCode,
    required this.createdByUserId,
    required this.createdAtUtc,
    required this.members,
  });
}

/// A single member of a group.
class GroupMemberModel {
  final String id;
  final String groupId;
  final String displayName;

  /// Null for anonymous participants.
  final String? linkedUserId;

  final GroupRole role;

  /// Positive integer; defaults to 1.
  final int weight;

  final DateTime createdAtUtc;

  const GroupMemberModel({
    required this.id,
    required this.groupId,
    required this.displayName,
    this.linkedUserId,
    required this.role,
    this.weight = 1,
    required this.createdAtUtc,
  }) : assert(weight > 0, 'weight must be a positive integer');

  bool get isAnonymous => linkedUserId == null;

  GroupMemberModel copyWith({
    String? displayName,
    GroupRole? role,
    int? weight,
  }) {
    return GroupMemberModel(
      id: id,
      groupId: groupId,
      displayName: displayName ?? this.displayName,
      linkedUserId: linkedUserId,
      role: role ?? this.role,
      weight: weight ?? this.weight,
      createdAtUtc: createdAtUtc,
    );
  }
}
