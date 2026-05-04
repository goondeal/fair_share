import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/routing/app_router.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';
import 'package:fair_share/src/features/groups/presentation/group_members_section.dart';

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

class _GroupDetailsBody extends StatelessWidget {
  final GroupDetails group;
  final String groupId;

  const _GroupDetailsBody({required this.group, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        // Members section (US2)
        GroupMembersSection(group: group, groupId: groupId),
        // Expenses section placeholder (US3)
        const _SectionPlaceholder(
          icon: Icons.receipt_long,
          label: 'Expenses (coming in next phase)',
        ),
      ],
    );
  }
}

class _SectionPlaceholder extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionPlaceholder({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.outline),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(color: Theme.of(context).colorScheme.outline)),
        ],
      ),
    );
  }
}
