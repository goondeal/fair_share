import 'package:fair_share/src/features/expenses/data/firestore_expenses_api.dart';
import 'package:fair_share/src/features/expenses/data/firestore_shares_api.dart';
import 'package:fair_share/src/features/expenses/domain/calculate_shares_use_case.dart';
import 'package:fair_share/src/features/groups/domain/group_models.dart';

/// Orchestrates full recomputation and persistence of derived outputs
/// (MemberShare + MemberTotals) for a group.
///
/// Called after any expense item mutation (add / update / delete)
/// to keep derived data consistent.
///
/// Workflow:
///   1. Fetch current active items via [FirestoreExpensesApi].
///   2. Build weight map from [GroupDetails.members].
///   3. Compute shares + totals via [CalculateSharesUseCase].
///   4. Atomically persist everything via [FirestoreSharesApi].
class PersistDerivedOutputsUseCase {
  final FirestoreExpensesApi _expensesApi;
  final FirestoreSharesApi _sharesApi;
  final CalculateSharesUseCase _calculator;

  const PersistDerivedOutputsUseCase({
    required FirestoreExpensesApi expensesApi,
    required FirestoreSharesApi sharesApi,
    CalculateSharesUseCase calculator = const CalculateSharesUseCase(),
  })  : _expensesApi = expensesApi,
        _sharesApi = sharesApi,
        _calculator = calculator;

  /// Run the full recomputation for [groupId] using current [members].
  ///
  /// [existingPaidByMemberId] should be populated from current
  /// [MemberTotals.totalPaidMinor] values to preserve approved payments.
  Future<void> execute({
    required String groupId,
    required List<GroupMemberModel> members,
    Map<String, int> existingPaidByMemberId = const {},
  }) async {
    if (members.isEmpty) return;

    final weights = {
      for (final m in members) m.id: m.weight,
    };
    final memberIds = weights.keys.toSet();

    final items = await _expensesApi.fetchActiveItems(groupId);

    final shares = _calculator.computeShares(
      groupId: groupId,
      items: items,
      weightsByMemberId: weights,
    );

    final totals = _calculator.computeTotals(
      groupId: groupId,
      shares: shares,
      memberIds: memberIds,
      existingPaidByMemberId: existingPaidByMemberId,
    );

    await _sharesApi.persistDerivedOutputs(
      groupId: groupId,
      shares: shares,
      totals: totals,
    );
  }
}
