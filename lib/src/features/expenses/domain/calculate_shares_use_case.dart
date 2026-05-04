import 'package:fair_share/src/core/money/weighted_split.dart';
import 'package:fair_share/src/features/expenses/domain/expense_models.dart';
import 'package:fair_share/src/features/expenses/domain/share_models.dart';

/// Pure-domain use-case: computes [MemberShare] and [MemberTotals] from
/// a list of expense items and member weights.
///
/// - Uses [WeightedSplit] for deterministic largest-remainder rounding.
/// - No I/O; all inputs are plain Dart objects.
class CalculateSharesUseCase {
  final WeightedSplit _splitter;

  const CalculateSharesUseCase({WeightedSplit splitter = const WeightedSplit()})
      : _splitter = splitter;

  /// Compute per-item per-member shares for the active (non-deleted) items.
  ///
  /// [items]           - all active expense items for the group.
  /// [weightsByMemberId] - each member's relative weight (positive int).
  /// [groupId]         - needed to populate [MemberShare.groupId].
  ///
  /// Returns a flat list of [MemberShare] entries.
  List<MemberShare> computeShares({
    required String groupId,
    required List<ExpenseItem> items,
    required Map<String, int> weightsByMemberId,
  }) {
    if (weightsByMemberId.isEmpty) return const [];
    final result = <MemberShare>[];

    for (final item in items) {
      if (item.isDeleted) continue;
      final split = _splitter.split(
        totalMinor: item.amountMinor,
        weightsByMemberId: weightsByMemberId,
      );
      for (final entry in split.sharesByMemberId.entries) {
        result.add(MemberShare(
          groupId: groupId,
          memberId: entry.key,
          itemId: item.id,
          amountMinor: entry.value,
        ));
      }
    }
    return result;
  }

  /// Aggregate per-item shares into per-member totals.
  /// [existingPaidByMemberId] preserves previously approved payments.
  List<MemberTotals> computeTotals({
    required String groupId,
    required List<MemberShare> shares,
    required Set<String> memberIds,
    Map<String, int> existingPaidByMemberId = const {},
  }) {
    final owedByMember = <String, int>{
      for (final id in memberIds) id: 0,
    };

    for (final share in shares) {
      owedByMember[share.memberId] =
          (owedByMember[share.memberId] ?? 0) + share.amountMinor;
    }

    return owedByMember.entries.map((entry) {
      final paid = existingPaidByMemberId[entry.key] ?? 0;
      return MemberTotals(
        groupId: groupId,
        memberId: entry.key,
        totalOwedMinor: entry.value,
        totalPaidMinor: paid,
        amountLeftMinor: entry.value - paid,
      );
    }).toList();
  }
}
