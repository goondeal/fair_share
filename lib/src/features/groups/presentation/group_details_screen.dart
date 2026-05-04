import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/routing/app_router.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/expenses/presentation/admin_breakdown_section.dart';
import 'package:fair_share/src/features/expenses/presentation/expenses_section.dart';
import 'package:fair_share/src/features/expenses/presentation/member_shares_section.dart';
import 'package:fair_share/src/features/expenses/presentation/member_totals_section.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';
import 'package:fair_share/src/features/groups/presentation/group_members_section.dart';
import 'package:fair_share/src/features/payments/presentation/create_pay_request_sheet.dart';
import 'package:fair_share/src/features/payments/presentation/pending_pay_requests_section.dart';

/// Shell screen for a single group. Hosts members section and will host
/// expenses section in User Story 3.
class GroupDetailsScreen extends ConsumerWidget {
  final String groupId;

  const GroupDetailsScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupAsync = ref.watch(groupDetailsProvider);
    final actionState = ref.watch(groupDetailsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: groupAsync.whenOrNull(
              data: (group) => Text(group?.name ?? ''),
            ) ??
            const Text('Group'),
      ),
      body: Column(
        children: [
          if (actionState is AsyncError)
            MaterialBanner(
              content: Text(actionState.error.toString()),
              actions: [
                TextButton(
                  onPressed: () =>
                      ref.invalidate(groupDetailsControllerProvider),
                  child: const Text('Dismiss'),
                ),
              ],
            ),
          Expanded(
            child: groupAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Error loading group: $err')),
              data: (group) {
                if (group == null) {
                  return const Center(child: Text('Group not found'));
                }
                return _GroupDetailsBody(group: group, groupId: groupId);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(
          AppRouter.addMember,
          arguments: groupId,
        ),
        icon: const Icon(Icons.person_add),
        label: const Text('Add member'),
      ),
    );
  }
}

class _GroupDetailsBody extends ConsumerWidget {
  final GroupDetails group;
  final String groupId;

  const _GroupDetailsBody({required this.group, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider).valueOrNull;
    final currentUserId = session?.user.id;
    final viewerMember = group.members
        .where((m) => m.linkedUserId == currentUserId)
        .firstOrNull;
    final viewerRole = viewerMember?.role ?? GroupRole.member;
    final isAdmin =
        viewerRole == GroupRole.superAdmin || viewerRole == GroupRole.admin;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        // Members section (US2)
        GroupMembersSection(group: group, groupId: groupId),
        const Divider(),
        // Expenses section — admins see all items; members see read-only (US3)
        ExpensesSection(groupId: groupId, viewerRole: viewerRole),
        const Divider(),
        if (isAdmin) ...[  // US3: admin breakdown
          AdminBreakdownSection(groupId: groupId),
          const Divider(),
          // US5: pending pay requests for admin review (T082)
          PendingPayRequestsSection(groupId: groupId),
          const Divider(),
        ] else ...[ // US4: member-scoped views (T072)
          MemberTotalsSection(groupId: groupId),
          const Divider(),
          MemberSharesSection(groupId: groupId),
          const Divider(),
          // US5: member pay request button (T082)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.payment),
              label: const Text('Request Payment'),
              onPressed: () =>
                  CreatePayRequestSheet.show(context, groupId),
            ),
          ),
          const Divider(),
        ],
      ],
    );
  }
}
