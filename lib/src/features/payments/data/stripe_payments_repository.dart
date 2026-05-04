import 'package:fair_share/src/features/payments/data/stripe_payments_api.dart';
import 'package:fair_share/src/features/payments/domain/payments_repository.dart';

/// Stripe-backed implementation of [PaymentsRepository] (tips only, MVP scope).
///
/// Delegates all Stripe SDK interaction to [StripePaymentsApi].
class StripePaymentsRepository implements PaymentsRepository {
  final StripePaymentsApi _api;

  const StripePaymentsRepository({required StripePaymentsApi api})
      : _api = api;

  @override
  Future<TipIntent> createTipIntent(
      int amountMinor, String currencyCode) async {
    return _api.createTipIntent(amountMinor, currencyCode);
  }

  @override
  Future<void> confirmTip(String paymentMethodId) async {
    await _api.confirmTip(paymentMethodId);
  }

  @override
  Stream<TipStatus> watchTipStatus(String tipId) {
    // Server-side Stripe webhooks handle final status updates.
    // MVP: emit a single pending event as a placeholder.
    return Stream.value(TipStatus.pending);
  }
}
