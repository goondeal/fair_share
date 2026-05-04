import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Re-exports [ViewerContext] from the groups repository and extends it with
/// convenience helpers used by authorization-aware UI and repository guards.
///
/// Callers should import this file instead of inlining role checks.
export 'package:fair_share/src/features/groups/domain/groups_repository.dart'
    show ViewerContext, GroupRole;

extension ViewerContextX on ViewerContext {
  /// True when the viewer has admin or super-admin privileges.
  bool get isAdmin =>
      role == GroupRole.admin || role == GroupRole.superAdmin;

  /// True when the viewer is a plain member (no admin privileges).
  bool get isMemberOnly => role == GroupRole.member;
}

/// Builds a [ViewerContext] for a user by matching their [userId] against the
/// group member list. Falls back to [GroupRole.member] if not found.
ViewerContext viewerContextFor({
  required String? userId,
  required List<dynamic> members,
}) {
  if (userId == null) {
    return const ViewerContext(memberId: '', role: GroupRole.member);
  }
  for (final m in members) {
    if (m.linkedUserId == userId) {
      return ViewerContext(memberId: m.id, role: m.role as GroupRole);
    }
  }
  return const ViewerContext(memberId: '', role: GroupRole.member);
}
