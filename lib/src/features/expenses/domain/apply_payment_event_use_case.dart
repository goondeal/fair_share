import 'package:fair_share/src/features/payments/data/firestore_pay_requests_repository.dart';
import 'package:fair_share/src/features/payments/domain/pay_request_models.dart';

/// Guards that a pay request is approved before any downstream action.
///
/// MemberTotals are no longer stored in Firestore — they are derived
/// client-side from memberShares + approved payRequests. Therefore this
/// use-case no longer writes to Firestore; it simply validates the approval
/// status so callers can rely on a consistent guard contract.
class ApplyPaymentEventUseCase {
  final FirestorePayRequestsRepository _payRequestsRepo;

  const ApplyPaymentEventUseCase({
    required FirestorePayRequestsRepository payRequestsRepo,
  }) : _payRequestsRepo = payRequestsRepo;

  /// Throws [StateError] if the pay request is not found or not approved.
  Future<void> execute({
    required String groupId,
    required String requestId,
  }) async {
    final request = await _payRequestsRepo.fetchById(groupId, requestId);

    if (request == null) {
      throw StateError('PayRequest $requestId not found in group $groupId');
    }

    if (request.status != PayRequestStatus.approved) {
      throw StateError(
        'Expected approved status for request $requestId '
        'but got: ${request.status}',
      );
    }
    // No Firestore write — totals are derived from memberShares + this request.
  }
}
