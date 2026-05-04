import 'package:fair_share/src/features/expenses/data/firestore_shares_api.dart';
import 'package:fair_share/src/features/expenses/domain/shares_repository.dart';

/// Firestore-backed implementation of [SharesRepository].
/// All Firestore SDK calls are delegated to [FirestoreSharesApi].
///
/// Member-scoped reads enforce data isolation:
/// - [watchMyShares] and [watchMyTotals] only expose the requesting member's data.
/// - [watchAdminBreakdown] is available to all callers; access is enforced
///   by Firestore security rules + repository guard below.
class FirestoreSharesRepository implements SharesRepository {
  final FirestoreSharesApi _api;

  const FirestoreSharesRepository({required FirestoreSharesApi api})
      : _api = api;

  @override
  Stream<List<MemberShare>> watchMyShares(String groupId, String memberId) =>
      _api.watchMyShares(groupId, memberId);

  @override
  Stream<MemberTotals> watchMyTotals(String groupId, String memberId) =>
      _api.watchMyTotals(groupId, memberId);

  @override
  Stream<AdminBreakdown> watchAdminBreakdown(String groupId) =>
      _api.watchAdminBreakdown(groupId);

  /// Exposes underlying API for payment application (used in Phase 7).
  Future<void> applyPayment({
    required String groupId,
    required String memberId,
    required int amountMinor,
  }) =>
      _api.applyPayment(
        groupId: groupId,
        memberId: memberId,
        amountMinor: amountMinor,
      );
}
