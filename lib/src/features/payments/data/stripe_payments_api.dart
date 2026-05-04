import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:fair_share/src/features/payments/domain/payments_repository.dart';

/// Stripe SDK boundary for the tips flow.
///
/// Only this class may import `flutter_stripe`. All payment-related Stripe
/// logic stays within this adapter; callers only use domain types.
class StripePaymentsApi {
  const StripePaymentsApi();

  /// Create a Stripe PaymentIntent for a tip of [amountMinor] in [currencyCode].
  ///
  /// In production this should call your server-side endpoint to create the
  /// PaymentIntent and return its client secret. For MVP the serverless call
  /// is stubbed — replace with a real HTTP call before release.
  Future<TipIntent> createTipIntent(
    int amountMinor,
    String currencyCode,
  ) async {
    // TODO(release): Replace with a real server-side endpoint call.
    // The client secret must come from your backend, never hardcoded client-side.
    throw UnimplementedError(
      'createTipIntent requires a server-side endpoint. '
      'See quickstart.md → Stripe setup section.',
    );
  }

  /// Present the Stripe payment sheet using [clientSecret].
  Future<void> presentPaymentSheet({required String clientSecret}) async {
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: 'Fair Share',
      ),
    );
    await Stripe.instance.presentPaymentSheet();
  }

  /// Confirm tip payment is complete. [paymentMethodId] is returned by Stripe.
  Future<void> confirmTip(String paymentMethodId) async {
    // Confirmation is handled server-side after the payment sheet resolves.
    // This is a no-op in the client MVP.
  }
}

final stripePaymentsApiProvider = Provider<StripePaymentsApi>(
  (_) => const StripePaymentsApi(),
);
