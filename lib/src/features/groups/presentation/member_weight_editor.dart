import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/groups/domain/group_models.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';

/// Dialog that allows an admin to edit a member's weight.
class MemberWeightEditor extends StatefulWidget {
  final String groupId;
  final GroupMemberModel member;
  final WidgetRef ref;

  const MemberWeightEditor({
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
    return showDialog<void>(
      context: context,
      builder: (_) => MemberWeightEditor(
        groupId: groupId,
        member: member,
        ref: ref,
      ),
    );
  }

  @override
  State<MemberWeightEditor> createState() => _MemberWeightEditorState();
}

class _MemberWeightEditorState extends State<MemberWeightEditor> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _controller =
        TextEditingController(text: widget.member.weight.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final weight = int.parse(_controller.text.trim());
    setState(() => _submitting = true);
    await widget.ref
        .read(groupDetailsControllerProvider.notifier)
        .setMemberWeight(
          groupId: widget.groupId,
          memberId: widget.member.id,
          weight: weight,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Weight — ${widget.member.displayName}'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Weight (≥ 1)',
            border: OutlineInputBorder(),
          ),
          validator: (v) {
            final n = int.tryParse(v ?? '');
            if (n == null || n < 1) return 'Must be an integer ≥ 1';
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
