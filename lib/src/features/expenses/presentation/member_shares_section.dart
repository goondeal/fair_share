import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/expenses/presentation/expenses_controller.dart';
import 'package:fair_share/src/features/expenses/presentation/member_shares_controller.dart';

/// Shows the current member's per-item shares.
/// Members see only their own share for each expense item.
class MemberSharesSection extends ConsumerWidget {
  final String groupId;

  const MemberSharesSection({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sharesAsync = ref.watch(mySharesProvider(groupId));
    final itemsAsync = ref.watch(groupExpensesProvider(groupId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            'My Expense Shares',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        sharesAsync.when(
          loading: () =>
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Could not load shares: $err',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          data: (shares) {
            if (shares.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No shares yet — expenses will appear here once added.'),
              );
            }

            // Build a title lookup from the items stream.
            final items = itemsAsync.valueOrNull ?? [];
            final titleById = {
              for (final item in items) item.id: item.title,
            };

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: shares.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final share = shares[index];
                final title = titleById[share.itemId] ?? share.itemId;
                final major = share.amountMinor / 100;
                return ListTile(
                  leading: const Icon(Icons.receipt_outlined),
                  title: Text(title),
                  trailing: Text(
                    major.toStringAsFixed(2),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
