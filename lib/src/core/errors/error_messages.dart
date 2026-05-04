/// Maps known exception types and error codes to user-facing messages.
///
/// Usage:
/// ```dart
/// final message = ErrorMessages.from(error);
/// ```
class ErrorMessages {
  ErrorMessages._();

  static const _fallback = 'Something went wrong. Please try again.';

  /// Returns a user-friendly message for [error].
  static String from(Object error) {
    final msg = error.toString().toLowerCase();

    // Firebase Auth
    if (msg.contains('user-not-found') || msg.contains('wrong-password')) {
      return 'Incorrect email or password.';
    }
    if (msg.contains('email-already-in-use')) {
      return 'An account with this email already exists.';
    }
    if (msg.contains('weak-password')) {
      return 'Password is too weak. Use at least 8 characters.';
    }
    if (msg.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    }
    if (msg.contains('too-many-requests') || msg.contains('quota-exceeded')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    if (msg.contains('network-request-failed') ||
        msg.contains('socketexception')) {
      return 'No internet connection. Check your network and retry.';
    }

    // Firestore / permissions
    if (msg.contains('permission-denied')) {
      return 'You don\'t have permission to perform this action.';
    }
    if (msg.contains('not-found')) {
      return 'The requested data could not be found.';
    }

    // Domain validation
    if (msg.contains('must be > 0') || msg.contains('must be >= 0')) {
      return 'Invalid amount. Please enter a positive number.';
    }
    if (msg.contains('cannot be empty')) {
      return 'This field cannot be empty.';
    }

    // Stripe
    if (msg.contains('card_declined')) {
      return 'Your card was declined. Please use a different payment method.';
    }
    if (msg.contains('insufficient_funds')) {
      return 'Insufficient funds. Please use a different card.';
    }

    return _fallback;
  }
}
