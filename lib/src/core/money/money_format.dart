/// Single formatter for all currency / money displays in the app.
///
/// All monetary values are stored in minor units (e.g. cents).
/// This class converts them to a human-readable string.
///
/// Usage:
/// ```dart
/// MoneyFormat.format(1099, 'USD');  // "10.99 USD"
/// MoneyFormat.compact(1099, 'USD'); // "10.99"
/// ```
class MoneyFormat {
  MoneyFormat._();

  /// Returns a formatted string like "10.99 USD".
  static String format(int amountMinor, String currencyCode) {
    final major = amountMinor / 100;
    return '${major.toStringAsFixed(2)} $currencyCode';
  }

  /// Returns just the decimal value with two decimal places: "10.99".
  static String compact(int amountMinor) {
    final major = amountMinor / 100;
    return major.toStringAsFixed(2);
  }

  /// Returns a signed string: "+10.99" or "-10.99", with currency suffix.
  static String signed(int amountMinor, String currencyCode) {
    final major = amountMinor / 100;
    final sign = major >= 0 ? '+' : '';
    return '$sign${major.toStringAsFixed(2)} $currencyCode';
  }

  /// Returns the major-unit double from minor units.
  static double toMajor(int amountMinor) => amountMinor / 100;

  /// Converts a major-unit double to minor units (rounds to nearest int).
  static int toMinor(double majorAmount) => (majorAmount * 100).round();
}
