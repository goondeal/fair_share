abstract class PaymentsRepository {
  Future<TipIntent> createTipIntent(int amountMinor, String currencyCode);
  Future<void> confirmTip(String paymentMethodId);
  Stream<TipStatus> watchTipStatus(String tipId);
}

class TipIntent {
  final String id;
  final String clientSecret;

  const TipIntent({
    required this.id,
    required this.clientSecret,
  });
}

enum TipStatus { pending, succeeded, failed }
