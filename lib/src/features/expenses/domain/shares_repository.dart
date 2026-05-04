import 'package:fair_share/src/features/expenses/domain/share_models.dart';

export 'package:fair_share/src/features/expenses/domain/share_models.dart';

abstract class SharesRepository {
  Stream<List<MemberShare>> watchMyShares(String groupId, String memberId);
  Stream<MemberTotals> watchMyTotals(String groupId, String memberId);
  Stream<AdminBreakdown> watchAdminBreakdown(String groupId);
}
