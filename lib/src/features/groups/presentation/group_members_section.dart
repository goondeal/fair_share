import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/groups/domain/group_models.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';
import 'package:fair_share/src/features/groups/presentation/member_actions.dart';
import 'package:fair_share/src/features/groups/presentation/member_weight_editor.dart';

/// Displays the list of members in a group with their roles and weights.
/// Admin actions (promote, set weight) are gated behind role checks.
class GroupMembersSection extends ConsumerWidget {
  final GroupDetails group;
  final String groupId;

  const GroupMembersSection({
    super.key,
    required this.group,
    required this.groupId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider).valueOrNull;
    final currentUserId = session?.user.id;

    // Determine the current user's role.
    final myMember = group.members
        .cast<GroupMemberModel?>()
        .firstWhere(
          (m) => m?.linkedUserId == currentUserId,
          orElse: () => null,
        );
    final isAdmin = myMember?.role == GroupRole.admin ||
        myMember?.role == GroupRole.superAdmin;
    final isSuperAdmin = myMember?.role == GroupRole.superAdmin;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            'Members (${group.members.length})',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        if (group.members.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No members yet.'),
          )
        else
          ...group.members.map(
            (member) => _MemberTile(
              member: member,
              groupId: groupId,
              canManage: isAdmin,
              canPromote: isSuperAdmin,
            ),
          ),
        const Divider(),
      ],
    );
  }
}

class _MemberTile extends ConsumerWidget {
  final GroupMemberModel member;
  final String groupId;
  final bool canManage;
  final bool canPromote;

  const _MemberTile({
    required this.member,
    required this.groupId,
    required this.canManage,
    required this.canPromote,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: CircleAvatar(
        child: Text(
          member.displayName.isNotEmpty
              ? member.displayName[0].toUpperCase()
              : '?',
        ),
      ),
      title: Text(member.displayName),
      subtitle: Row(
        children: [
          _RoleBadge(role: member.role),
          const SizedBox(width: 8),
          Text('Weight: ${member.weight}',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      trailing: canManage
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit weight',
                  icon: const Icon(Icons.linear_scale),
                  onPressed: () => MemberWeightEditor.show(
                    context,
                    ref: ref,
                    groupId: groupId,
                    member: member,
                  ),
                ),
                if (canPromote)
                  IconButton(
                    tooltip: 'Member actions',
                    icon: const Icon(Icons.more_vert),
                    onPressed: () => MemberActionsSheet.show(
                      context,
                      ref: ref,
                      groupId: groupId,
                      member: member,
                    ),
                  ),
              ],
            )
          : null,
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final GroupRole role;

  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (role) {
      GroupRole.superAdmin => ('Super admin', Colors.deepPurple),
      GroupRole.admin => ('Admin', Colors.indigo),
      GroupRole.member => ('Member', Colors.grey),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
