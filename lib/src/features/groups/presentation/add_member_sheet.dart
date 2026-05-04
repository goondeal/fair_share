import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';

/// Bottom sheet for adding a member — by email/phone or anonymously.
class AddMemberSheet extends ConsumerStatefulWidget {
  final String groupId;

  const AddMemberSheet({super.key, required this.groupId});

  static Future<void> show(BuildContext context, {required String groupId}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddMemberSheet(groupId: groupId),
    );
  }

  @override
  ConsumerState<AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends ConsumerState<AddMemberSheet> {
  bool _anonymous = false;
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final controller =
        ref.read(groupDetailsControllerProvider.notifier);

    if (_anonymous) {
      await controller.addMemberAnonymous(
        groupId: widget.groupId,
        displayName: _nameController.text.trim(),
      );
    } else {
      await controller.addMemberByContact(
        groupId: widget.groupId,
        emailOrPhone: _contactController.text.trim(),
        mode: MemberAddMode.direct,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        ref.watch(groupDetailsControllerProvider) is AsyncLoading;
    final media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, media.viewInsets.bottom + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Add member',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Anonymous (name only)'),
              value: _anonymous,
              onChanged: (v) => setState(() => _anonymous = v),
            ),
            const SizedBox(height: 8),
            if (_anonymous)
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Display name',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              )
            else
              TextFormField(
                controller: _contactController,
                decoration: const InputDecoration(
                  labelText: 'Email or phone',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: isLoading ? null : _submit,
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
