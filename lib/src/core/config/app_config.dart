class AppConfig {
  final String stripePublishableKey;
  final bool enableLogging;

  const AppConfig({
    required this.stripePublishableKey,
    required this.enableLogging,
  });

  factory AppConfig.dev() {
    return const AppConfig(
      stripePublishableKey: '',
      enableLogging: true,
    );
  }
}
