import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/routing/app_router.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/groups/presentation/groups_list_controller.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';

class GroupsListScreen extends ConsumerWidget {
  const GroupsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My groups'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: groups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Failed to load groups: $error'),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('No groups yet. Create your first group.'),
            );
          }

          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final group = items[index];
              return ListTile(
                title: Text(group.name),
                subtitle: Text(group.currencyCode),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ref.read(selectedGroupIdProvider.notifier).state = group.id;
                  Navigator.of(context).pushNamed(
                    AppRouter.groupDetails,
                    arguments: group.id,
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed(AppRouter.createGroup);
        },
        icon: const Icon(Icons.group_add),
        label: const Text('Create group'),
      ),
    );
  }
}
