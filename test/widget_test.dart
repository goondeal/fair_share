// Automated smoke tests for Fair Share.
//
// These tests verify that core widget building blocks work in isolation,
// without requiring Firebase or Stripe dependencies.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fair_share/src/app/widgets/async_state_widgets.dart';
import 'package:fair_share/src/core/money/money_format.dart';
import 'package:fair_share/src/app/layout/responsive.dart';
import 'package:fair_share/src/core/errors/error_messages.dart';

void main() {
  group('Material app smoke test', () {
    testWidgets('renders text widget', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Text('Fair Share'),
          ),
        ),
      );
      expect(find.text('Fair Share'), findsOneWidget);
    });
  });

  group('MoneyFormat', () {
    test('format returns major units with currency', () {
      expect(MoneyFormat.format(1099, 'USD'), '10.99 USD');
    });

    test('compact returns decimal only', () {
      expect(MoneyFormat.compact(500), '5.00');
    });

    test('signed positive', () {
      expect(MoneyFormat.signed(200, 'GBP'), '+2.00 GBP');
    });

    test('toMinor round-trips', () {
      expect(MoneyFormat.toMinor(MoneyFormat.toMajor(1099)), 1099);
    });
  });

  group('ErrorMessages', () {
    test('maps network error', () {
      final msg = ErrorMessages.from(
          Exception('network-request-failed: no connection'));
      expect(msg, contains('internet'));
    });

    test('maps permission denied', () {
      final msg = ErrorMessages.from(Exception('permission-denied'));
      expect(msg, contains('permission'));
    });

    test('falls back to generic message for unknown errors', () {
      final msg = ErrorMessages.from(Exception('some-random-error-xyz'));
      expect(msg, contains('wrong'));
    });
  });

  group('Async state widgets', () {
    testWidgets('LoadingWidget shows CircularProgressIndicator',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: LoadingWidget())),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('EmptyStateWidget shows message', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget(
              icon: Icons.inbox,
              message: 'Nothing here',
            ),
          ),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
    });

    testWidgets('EmptyStateWidget shows action button when provided',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget(
              icon: Icons.inbox,
              message: 'Nothing here',
              actionLabel: 'Add item',
              onAction: () {},
            ),
          ),
        ),
      );
      expect(find.text('Add item'), findsOneWidget);
    });
  });

  group('Responsive', () {
    testWidgets('phone width returns phone size', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      late Responsive r;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(builder: (ctx) {
            r = Responsive.of(ctx);
            return const SizedBox();
          }),
        ),
      );
      expect(r.isPhone, isTrue);
      expect(r.isTabletOrLarger, isFalse);
    });
  });
}
