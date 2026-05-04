import 'package:flutter/material.dart';

/// Screen size breakpoints.
enum ScreenSize { phone, tablet, desktop }

/// Responsive layout helpers for phone / tablet / web.
///
/// Usage:
/// ```dart
/// final size = Responsive.of(context);
/// if (size.isTabletOrLarger) ...
/// ```
class Responsive {
  final ScreenSize _size;

  const Responsive._(this._size);

  factory Responsive.of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1024) return const Responsive._(ScreenSize.desktop);
    if (width >= 600) return const Responsive._(ScreenSize.tablet);
    return const Responsive._(ScreenSize.phone);
  }

  bool get isPhone => _size == ScreenSize.phone;
  bool get isTablet => _size == ScreenSize.tablet;
  bool get isDesktop => _size == ScreenSize.desktop;
  bool get isTabletOrLarger => _size != ScreenSize.phone;

  /// Horizontal content padding appropriate for the current screen size.
  EdgeInsets get contentPadding => switch (_size) {
        ScreenSize.phone => const EdgeInsets.symmetric(horizontal: 16),
        ScreenSize.tablet => const EdgeInsets.symmetric(horizontal: 32),
        ScreenSize.desktop => const EdgeInsets.symmetric(horizontal: 120),
      };

  /// Maximum content width for centred layouts.
  double get maxContentWidth => switch (_size) {
        ScreenSize.phone => double.infinity,
        ScreenSize.tablet => 720,
        ScreenSize.desktop => 960,
      };

  /// Number of columns in a grid layout.
  int get gridColumns => switch (_size) {
        ScreenSize.phone => 1,
        ScreenSize.tablet => 2,
        ScreenSize.desktop => 3,
      };

  /// Returns [phone], [tablet], or [desktop] value depending on screen size.
  T when<T>({
    required T phone,
    required T tablet,
    required T desktop,
  }) =>
      switch (_size) {
        ScreenSize.phone => phone,
        ScreenSize.tablet => tablet,
        ScreenSize.desktop => desktop,
      };
}

/// Centres and constrains [child] to [Responsive.maxContentWidth].
class ResponsiveWrapper extends StatelessWidget {
  final Widget child;

  const ResponsiveWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: r.maxContentWidth),
        child: child,
      ),
    );
  }
}
