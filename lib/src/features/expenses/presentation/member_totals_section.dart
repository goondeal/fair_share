import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/expenses/presentation/member_shares_controller.dart';

/// Shows the current member's aggregated totals (owed / paid / left).
/// Only visible to plain members — admins see [AdminBreakdownSection] instead.
class MemberTotalsSection extends ConsumerWidget {
  final String groupId;

  const MemberTotalsSection({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalsAsync = ref.watch(myTotalsProvider(groupId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            'My Totals',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        totalsAsync.when(
          loading: () =>
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Could not load totals: $err',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          data: (totals) => totals == null
              ? const SizedBox.shrink()
              : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _TotalRow(
                      label: 'Total owed',
                      amountMinor: totals.totalOwedMinor,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    _TotalRow(
                      label: 'Total paid',
                      amountMinor: totals.totalPaidMinor,
                      color: Colors.green.shade600,
                    ),
                    const Divider(height: 24),
                    _TotalRow(
                      label: 'Amount left',
                      amountMinor: totals.amountLeftMinor,
                      color: totals.amountLeftMinor > 0
                          ? Theme.of(context).colorScheme.error
                          : Colors.green.shade600,
                      bold: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final int amountMinor;
  final Color color;
  final bool bold;

  const _TotalRow({
    required this.label,
    required this.amountMinor,
    required this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final major = amountMinor / 100;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
        ),
        Text(
          major.toStringAsFixed(2),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
        ),
      ],
    );
  }
}
