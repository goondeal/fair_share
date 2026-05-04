import 'package:fair_share/src/features/expenses/data/firestore_expenses_api.dart';
import 'package:fair_share/src/features/expenses/data/firestore_shares_api.dart';
import 'package:fair_share/src/features/expenses/domain/calculate_shares_use_case.dart';
import 'package:fair_share/src/features/groups/domain/group_models.dart';

/// Recomputes and persists per-item member shares after any expense mutation.
///
/// MemberTotals are NOT persisted here — they are derived client-side
/// from memberShares + approved payRequests.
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

  Future<void> execute({
    required String groupId,
    required List<GroupMemberModel> members,
  }) async {
    if (members.isEmpty) return;

    final weights = {for (final m in members) m.id: m.weight};
    final items = await _expensesApi.fetchActiveItems(groupId);

    final shares = _calculator.computeShares(
      groupId: groupId,
      items: items,
      weightsByMemberId: weights,
    );

    await _sharesApi.persistShares(groupId: groupId, shares: shares);
  }
}
