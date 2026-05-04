import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/di/app_providers.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

final groupsListProvider = StreamProvider<List<GroupSummary>>((ref) {
  final auth = ref.watch(authSessionProvider);
  final repository = ref.watch(groupsRepositoryProvider);

  return auth.when(
    data: (session) {
      if (session == null) {
        return Stream.value(const <GroupSummary>[]);
      }
      return repository.watchMyGroups(session.user.id);
    },
    loading: () => Stream.value(const <GroupSummary>[]),
    error: (error, stackTrace) => Stream.value(const <GroupSummary>[]),
  );
});
