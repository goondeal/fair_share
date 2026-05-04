import 'package:fair_share/src/features/expenses/data/firestore_shares_api.dart';
import 'package:fair_share/src/features/expenses/domain/shares_repository.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Firestore-backed implementation of [SharesRepository].
/// MemberTotals are NOT stored in Firestore — they are derived client-side
/// from memberShares + approved payRequests (see member_shares_controller.dart).
class FirestoreSharesRepository implements SharesRepository {
  final FirestoreSharesApi _api;

  const FirestoreSharesRepository({required FirestoreSharesApi api})
      : _api = api;

  @override
  Stream<List<MemberShare>> watchMyShares(String groupId, String memberId) =>
      _api.watchMyShares(groupId, memberId);

  /// Admin-only: streams all shares. Fails fast if not admin (T073).
  @override
  Stream<List<MemberShare>> watchAllShares(
    String groupId, {
    GroupRole callerRole = GroupRole.member,
  }) {
    if (callerRole != GroupRole.admin && callerRole != GroupRole.superAdmin) {
      return Stream.error(
        StateError(
          'watchAllShares requires admin or superAdmin role, '
          'but caller has role: $callerRole',
        ),
      );
    }
    return _api.watchAllMemberShares(groupId);
  }
}
