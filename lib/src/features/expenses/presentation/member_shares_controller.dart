import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/di/app_providers.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/expenses/domain/share_models.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';

// ── Providers ─────────────────────────────────────────────────────────────────

/// Derives the viewing member's id from the current auth session + group data.
/// Returns empty string when not yet resolved.
final _viewerMemberIdProvider = Provider.family<String, String>((ref, groupId) {
  final session = ref.watch(authSessionProvider).valueOrNull;
  final groupAsync = ref.watch(groupDetailsProvider);
  final group = groupAsync.valueOrNull;
  if (session == null || group == null) return '';
  final match = group.members
      .where((m) => m.linkedUserId == session.user.id)
      .firstOrNull;
  return match?.id ?? '';
});

/// Streams the current member's per-item shares for [groupId].
/// Member-scoped: only the viewer's own shares are returned.
final mySharesProvider =
    StreamProvider.family<List<MemberShare>, String>((ref, groupId) {
  final memberId = ref.watch(_viewerMemberIdProvider(groupId));
  if (memberId.isEmpty) return const Stream.empty();
  return ref.watch(sharesRepositoryProvider).watchMyShares(groupId, memberId);
});

/// Streams the current member's aggregated totals (owed / paid / left) for [groupId].
final myTotalsProvider =
    StreamProvider.family<MemberTotals, String>((ref, groupId) {
  final memberId = ref.watch(_viewerMemberIdProvider(groupId));
  if (memberId.isEmpty) return const Stream.empty();
  return ref.watch(sharesRepositoryProvider).watchMyTotals(groupId, memberId);
});
