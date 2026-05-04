class Money {
  final int amountMinor;
  final String currencyCode;

  const Money({
    required this.amountMinor,
    required this.currencyCode,
  });

  Money copyWith({int? amountMinor}) {
    return Money(
      amountMinor: amountMinor ?? this.amountMinor,
      currencyCode: currencyCode,
    );
  }

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money(
      amountMinor: amountMinor + other.amountMinor,
      currencyCode: currencyCode,
    );
  }

  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money(
      amountMinor: amountMinor - other.amountMinor,
      currencyCode: currencyCode,
    );
  }

  void _assertSameCurrency(Money other) {
    if (currencyCode != other.currencyCode) {
      throw ArgumentError('Currency mismatch: $currencyCode vs ${other.currencyCode}');
    }
  }
}
