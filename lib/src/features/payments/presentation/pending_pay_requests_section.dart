import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/payments/domain/pay_request_models.dart';
import 'package:fair_share/src/features/payments/presentation/pay_requests_controller.dart';

/// Admin section showing pending pay requests with approve / reject actions.
class PendingPayRequestsSection extends ConsumerWidget {
  final String groupId;

  const PendingPayRequestsSection({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(pendingPayRequestsProvider(groupId));
    final actionState = ref.watch(payRequestsControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            'Pending Pay Requests',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        if (actionState is AsyncError)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              actionState.error.toString(),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        requestsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Error: $err',
                style:
                    TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
          data: (requests) {
            if (requests.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('No pending requests.'),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: requests.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final req = requests[index];
                return _PendingRequestTile(
                  groupId: groupId,
                  request: req,
                  loading: actionState is AsyncLoading,
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _PendingRequestTile extends ConsumerWidget {
  final String groupId;
  final PayRequestModel request;
  final bool loading;

  const _PendingRequestTile({
    required this.groupId,
    required this.request,
    required this.loading,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final major = request.amountMinor / 100;
    return ListTile(
      leading: const Icon(Icons.payment),
      title: Text(
        '${request.requestedByMemberId.substring(0, 6)}… — ${major.toStringAsFixed(2)}',
      ),
      subtitle: request.note != null ? Text(request.note!) : null,
      trailing: loading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Approve',
                  icon: const Icon(Icons.check_circle_outline,
                      color: Colors.green),
                  onPressed: () => ref
                      .read(payRequestsControllerProvider.notifier)
                      .approvePayRequest(
                        groupId: groupId,
                        requestId: request.id,
                      ),
                ),
                IconButton(
                  tooltip: 'Reject',
                  icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                  onPressed: () => ref
                      .read(payRequestsControllerProvider.notifier)
                      .rejectPayRequest(
                        groupId: groupId,
                        requestId: request.id,
                      ),
                ),
              ],
            ),
    );
  }
}
