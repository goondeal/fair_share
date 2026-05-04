import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/di/app_providers.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';
import 'package:fair_share/src/features/groups/domain/groups_use_cases.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final groupsUseCasesProvider = Provider<GroupsUseCases>((ref) {
  return GroupsUseCases(ref.watch(groupsRepositoryProvider));
});

/// Holds the currently viewed group id for detail screens.
final selectedGroupIdProvider = StateProvider<String?>((ref) => null);

/// Streams full group details for the currently selected group.
final groupDetailsProvider = StreamProvider<GroupDetails?>((ref) {
  final groupId = ref.watch(selectedGroupIdProvider);
  if (groupId == null) return const Stream.empty();

  final session = ref.watch(authSessionProvider).valueOrNull;
  if (session == null) return const Stream.empty();

  final viewer = ViewerContext(
    memberId: session.user.id,
    role: GroupRole.member, // conservative default; repo adjusts server-side
  );

  return ref
      .watch(groupsUseCasesProvider)
      .watchGroup(groupId, viewer);
});

// ── Controller ───────────────────────────────────────────────────────────────

class GroupDetailsController extends StateNotifier<AsyncValue<void>> {
  final GroupsUseCases _useCases;

  GroupDetailsController(this._useCases) : super(const AsyncData(null));

  Future<void> createGroup(String name, String currencyCode) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _useCases.createGroup(name: name, currencyCode: currencyCode),
    );
  }

  Future<void> addMemberByContact({
    required String groupId,
    required String emailOrPhone,
    required MemberAddMode mode,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _useCases.addMemberByContact(
        groupId: groupId,
        emailOrPhone: emailOrPhone,
        mode: mode,
      ),
    );
  }

  Future<void> addMemberAnonymous({
    required String groupId,
    required String displayName,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _useCases.addMemberAnonymous(
        groupId: groupId,
        displayName: displayName,
      ),
    );
  }

  Future<void> setMemberRole({
    required String groupId,
    required String memberId,
    required GroupRole role,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _useCases.setMemberRole(
        groupId: groupId,
        memberId: memberId,
        role: role,
      ),
    );
  }

  Future<void> setMemberWeight({
    required String groupId,
    required String memberId,
    required int weight,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _useCases.setMemberWeight(
        groupId: groupId,
        memberId: memberId,
        weight: weight,
      ),
    );
  }
}

final groupDetailsControllerProvider =
    StateNotifierProvider<GroupDetailsController, AsyncValue<void>>((ref) {
  return GroupDetailsController(ref.watch(groupsUseCasesProvider));
});
