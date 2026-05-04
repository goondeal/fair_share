import 'package:fair_share/src/features/expenses/data/firestore_shares_api.dart';
import 'package:fair_share/src/features/payments/data/firestore_pay_requests_repository.dart';
import 'package:fair_share/src/features/payments/domain/pay_request_models.dart';

/// Applies an approved pay request to the member's totals.
///
/// Key invariant (T083): totals are updated **only** when a pay request
/// transitions to [PayRequestStatus.approved]. Pending requests have zero
/// impact on balances.
///
/// Workflow:
///   1. Fetch the pay request by id.
///   2. Guard: abort if status is not [approved].
///   3. Increment [MemberTotals.totalPaidMinor] by the request amount via
///      [FirestoreSharesApi.applyPayment] (uses a Firestore transaction).
class ApplyPaymentEventUseCase {
  final FirestorePayRequestsRepository _payRequestsRepo;
  final FirestoreSharesApi _sharesApi;

  const ApplyPaymentEventUseCase({
    required FirestorePayRequestsRepository payRequestsRepo,
    required FirestoreSharesApi sharesApi,
  })  : _payRequestsRepo = payRequestsRepo,
        _sharesApi = sharesApi;

  /// Apply the approved pay request identified by [requestId] to totals.
  ///
  /// Throws [StateError] if the pay request is not found or not approved.
  Future<void> execute({
    required String groupId,
    required String requestId,
  }) async {
    final request = await _payRequestsRepo.fetchById(groupId, requestId);

    if (request == null) {
      throw StateError('PayRequest $requestId not found in group $groupId');
    }

    // Guard — totals update only on approval (T083).
    if (request.status != PayRequestStatus.approved) {
      throw StateError(
        'Cannot apply payment for request $requestId: '
        'status is ${request.status}, expected approved.',
      );
    }

    await _sharesApi.applyPayment(
      groupId: groupId,
      memberId: request.requestedByMemberId,
      amountMinor: request.amountMinor,
    );
  }
}
