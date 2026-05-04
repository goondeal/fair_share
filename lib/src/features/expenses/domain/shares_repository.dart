import 'package:fair_share/src/features/expenses/domain/share_models.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

export 'package:fair_share/src/features/expenses/domain/share_models.dart';

abstract class SharesRepository {
  Stream<List<MemberShare>> watchMyShares(String groupId, String memberId);
  Stream<MemberTotals> watchMyTotals(String groupId, String memberId);
  /// Requires [callerRole] to be admin or superAdmin; fails fast otherwise.
  Stream<AdminBreakdown> watchAdminBreakdown(
    String groupId, {
    GroupRole callerRole = GroupRole.member,
  });
}
