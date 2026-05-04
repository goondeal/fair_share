import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/expenses/domain/expenses_repository.dart';
import 'package:fair_share/src/features/expenses/presentation/expenses_controller.dart';
import 'package:fair_share/src/features/expenses/presentation/edit_expense_item_sheet.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Displays the list of expense items for a group.
/// Admins can add / edit / delete items from here.
class ExpensesSection extends ConsumerWidget {
  final String groupId;
  final GroupRole viewerRole;

  const ExpensesSection({
    super.key,
    required this.groupId,
    required this.viewerRole,
  });

  bool get _isAdmin =>
      viewerRole == GroupRole.superAdmin || viewerRole == GroupRole.admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(groupExpensesProvider(groupId));
    final actionState = ref.watch(expensesControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Text(
                'Expenses',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              if (_isAdmin)
                IconButton(
                  tooltip: 'Add expense',
                  icon: const Icon(Icons.add),
                  onPressed: () => EditExpenseItemSheet.show(
                    context,
                    groupId: groupId,
                  ),
                ),
            ],
          ),
        ),
        if (actionState is AsyncError)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              actionState.error.toString(),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        expensesAsync.when(
          loading: () =>
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Error loading expenses: $err'),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('No expenses yet.'),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return _ExpenseItemTile(
                  item: item,
                  groupId: groupId,
                  canEdit: _isAdmin,
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _ExpenseItemTile extends ConsumerWidget {
  final ExpenseItem item;
  final String groupId;
  final bool canEdit;

  const _ExpenseItemTile({
    required this.item,
    required this.groupId,
    required this.canEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      title: Text(item.title),
      subtitle: Text(_formatAmount(item.amountMinor)),
      trailing: canEdit
          ? PopupMenuButton<_ItemAction>(
              onSelected: (action) =>
                  _handleAction(context, ref, action),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _ItemAction.edit,
                  child: Text('Edit'),
                ),
                PopupMenuItem(
                  value: _ItemAction.delete,
                  child: Text('Delete'),
                ),
              ],
            )
          : null,
    );
  }

  String _formatAmount(int minor) {
    final major = minor / 100;
    return major.toStringAsFixed(2);
  }

  void _handleAction(
    BuildContext context,
    WidgetRef ref,
    _ItemAction action,
  ) {
    switch (action) {
      case _ItemAction.edit:
        EditExpenseItemSheet.show(context, groupId: groupId, existing: item);
      case _ItemAction.delete:
        ref.read(expensesControllerProvider.notifier).deleteItem(
              groupId: groupId,
              itemId: item.id,
            );
    }
  }
}

enum _ItemAction { edit, delete }
