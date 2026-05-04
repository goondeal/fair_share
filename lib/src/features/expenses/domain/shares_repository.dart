abstract class SharesRepository {
  Stream<List<MemberShare>> watchMyShares(String groupId, String memberId);
  Stream<MemberTotals> watchMyTotals(String groupId, String memberId);
  Stream<AdminBreakdown> watchAdminBreakdown(String groupId);
}

class MemberShare {
  final String memberId;
  final String itemId;
  final int amountMinor;

  const MemberShare({
    required this.memberId,
    required this.itemId,
    required this.amountMinor,
  });
}

class MemberTotals {
  final String memberId;
  final int totalOwedMinor;
  final int totalPaidMinor;
  final int amountLeftMinor;

  const MemberTotals({
    required this.memberId,
    required this.totalOwedMinor,
    required this.totalPaidMinor,
    required this.amountLeftMinor,
  });
}

class AdminBreakdown {
  final Map<String, int> totalsByMemberId;

  const AdminBreakdown({required this.totalsByMemberId});
}
