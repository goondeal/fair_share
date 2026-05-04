import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/groups/domain/group_models.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';

/// Bottom sheet shown by a super admin to promote/demote a member.
class MemberActionsSheet extends StatelessWidget {
  final String groupId;
  final GroupMemberModel member;
  final WidgetRef ref;

  const MemberActionsSheet({
    super.key,
    required this.groupId,
    required this.member,
    required this.ref,
  });

  static Future<void> show(
    BuildContext context, {
    required WidgetRef ref,
    required String groupId,
    required GroupMemberModel member,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (_) => MemberActionsSheet(
        groupId: groupId,
        member: member,
        ref: ref,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = member.role == GroupRole.admin;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(member.displayName),
            subtitle: Text(_roleLabel(member.role)),
          ),
          const Divider(height: 1),
          if (!isAdmin)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('Promote to admin'),
              onTap: () {
                ref
                    .read(groupDetailsControllerProvider.notifier)
                    .setMemberRole(
                      groupId: groupId,
                      memberId: member.id,
                      role: GroupRole.admin,
                    );
                Navigator.of(context).pop();
              },
            ),
          if (isAdmin)
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Demote to member'),
              onTap: () {
                ref
                    .read(groupDetailsControllerProvider.notifier)
                    .setMemberRole(
                      groupId: groupId,
                      memberId: member.id,
                      role: GroupRole.member,
                    );
                Navigator.of(context).pop();
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _roleLabel(GroupRole role) => switch (role) {
        GroupRole.superAdmin => 'Super admin',
        GroupRole.admin => 'Admin',
        GroupRole.member => 'Member',
      };
}
