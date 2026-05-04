import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/di/app_providers.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/expenses/domain/share_models.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';

/// Admin-only section showing per-member owed / paid / left totals for a group.
class AdminBreakdownSection extends ConsumerWidget {
  final String groupId;

  const AdminBreakdownSection({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakdownAsync = ref.watch(_adminBreakdownProvider(groupId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            'Group breakdown',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        breakdownAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Error loading breakdown: $err'),
          ),
          data: (breakdown) {
            if (breakdown.totalsByMemberId.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('No data yet.'),
              );
            }
            final entries = breakdown.totalsByMemberId.entries.toList();
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final totals = entries[index].value;
                return _TotalsRow(totals: totals);
              },
            );
          },
        ),
      ],
    );
  }
}

final _adminBreakdownProvider =
    StreamProvider.family<AdminBreakdown, String>((ref, groupId) {
  // Derive viewer role to satisfy the repository guardrail (T073).
  final session = ref.watch(authSessionProvider).valueOrNull;
  final group = ref.watch(groupDetailsProvider).valueOrNull;
  GroupRole callerRole = GroupRole.member;
  if (session != null && group != null) {
    final match = group.members
        .where((m) => m.linkedUserId == session.user.id)
        .firstOrNull;
    callerRole = match?.role ?? GroupRole.member;
  }
  return ref
      .watch(sharesRepositoryProvider)
      .watchAdminBreakdown(groupId, callerRole: callerRole);
});

class _TotalsRow extends StatelessWidget {
  final MemberTotals totals;

  const _TotalsRow({required this.totals});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              totals.memberId,
              style: theme.textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          _AmountChip(
            label: 'Owed',
            minor: totals.totalOwedMinor,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          _AmountChip(
            label: 'Paid',
            minor: totals.totalPaidMinor,
            color: Colors.green,
          ),
          const SizedBox(width: 8),
          _AmountChip(
            label: 'Left',
            minor: totals.amountLeftMinor,
            color: totals.amountLeftMinor > 0
                ? theme.colorScheme.error
                : Colors.green,
          ),
        ],
      ),
    );
  }
}

class _AmountChip extends StatelessWidget {
  final String label;
  final int minor;
  final Color color;

  const _AmountChip({
    required this.label,
    required this.minor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final amount = (minor / 100).toStringAsFixed(2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: color),
        ),
        Text(
          amount,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
