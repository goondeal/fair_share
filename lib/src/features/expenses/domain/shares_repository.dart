import 'package:fair_share/src/features/expenses/domain/share_models.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

export 'package:fair_share/src/features/expenses/domain/share_models.dart';

abstract class SharesRepository {
  /// Streams shares for a single member (member-scoped).
  Stream<List<MemberShare>> watchMyShares(String groupId, String memberId);

  /// Streams all shares in the group (admin-scoped).
  /// Requires [callerRole] to be admin or superAdmin; fails fast otherwise.
  Stream<List<MemberShare>> watchAllShares(
    String groupId, {
    GroupRole callerRole = GroupRole.member,
  });
}
