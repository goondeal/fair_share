/// A single member's share of one expense item (derived).
/// Invariant: sum of all shares for an item == item.amountMinor.
class MemberShare {
  final String groupId;
  final String memberId;
  final String itemId;

  /// Amount this member owes for this item in minor currency units.
  final int amountMinor;

  const MemberShare({
    required this.groupId,
    required this.memberId,
    required this.itemId,
    required this.amountMinor,
  });
}

/// Aggregated totals for a single member across all items in a group (derived).
/// Invariant: amountLeftMinor == totalOwedMinor - totalPaidMinor.
class MemberTotals {
  final String groupId;
  final String memberId;
  final int totalOwedMinor;
  final int totalPaidMinor;
  final int amountLeftMinor;

  const MemberTotals({
    required this.groupId,
    required this.memberId,
    required this.totalOwedMinor,
    required this.totalPaidMinor,
    required this.amountLeftMinor,
  });

  MemberTotals copyWith({
    int? totalOwedMinor,
    int? totalPaidMinor,
  }) {
    final owed = totalOwedMinor ?? this.totalOwedMinor;
    final paid = totalPaidMinor ?? this.totalPaidMinor;
    return MemberTotals(
      groupId: groupId,
      memberId: memberId,
      totalOwedMinor: owed,
      totalPaidMinor: paid,
      amountLeftMinor: owed - paid,
    );
  }
}

/// Admin-only view: all members' totals for a group.
class AdminBreakdown {
  /// memberId → MemberTotals
  final Map<String, MemberTotals> totalsByMemberId;

  const AdminBreakdown({required this.totalsByMemberId});
}
