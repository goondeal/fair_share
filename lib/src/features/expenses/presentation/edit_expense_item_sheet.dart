import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/expenses/domain/expenses_repository.dart';
import 'package:fair_share/src/features/expenses/presentation/expenses_controller.dart';

/// Modal bottom sheet for adding or editing an expense item.
class EditExpenseItemSheet extends ConsumerStatefulWidget {
  final String groupId;
  final ExpenseItem? existing;

  const EditExpenseItemSheet({
    super.key,
    required this.groupId,
    this.existing,
  });

  static Future<void> show(
    BuildContext context, {
    required String groupId,
    ExpenseItem? existing,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditExpenseItemSheet(groupId: groupId, existing: existing),
    );
  }

  @override
  ConsumerState<EditExpenseItemSheet> createState() =>
      _EditExpenseItemSheetState();
}

class _EditExpenseItemSheetState extends ConsumerState<EditExpenseItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existing?.title ?? '');
    _amountController = TextEditingController(
      text: widget.existing != null
          ? (widget.existing!.amountMinor / 100).toStringAsFixed(2)
          : '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final amountMajor = double.parse(_amountController.text.trim());
    final amountMinor = (amountMajor * 100).round();

    final controller = ref.read(expensesControllerProvider.notifier);

    if (_isEditing) {
      await controller.updateItem(
        groupId: widget.groupId,
        itemId: widget.existing!.id,
        patch: ExpenseItemPatch(title: title, amountMinor: amountMinor),
      );
    } else {
      await controller.addItem(
        groupId: widget.groupId,
        title: title,
        amountMinor: amountMinor,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? 'Edit expense' : 'Add expense',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
                prefixText: '',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                final parsed = double.tryParse(v.trim());
                if (parsed == null || parsed < 0) return 'Enter a valid amount';
                return null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submit,
              child: Text(_isEditing ? 'Save' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }
}
