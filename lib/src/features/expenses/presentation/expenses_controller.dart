import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/di/app_providers.dart';
import 'package:fair_share/src/features/expenses/domain/expenses_repository.dart';
import 'package:fair_share/src/features/expenses/domain/persist_derived_outputs_use_case.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_controller.dart';

// ── Providers ─────────────────────────────────────────────────────────────────

/// Streams active expense items for the currently selected group.
final groupExpensesProvider = StreamProvider.family<List<ExpenseItem>, String>(
  (ref, groupId) {
    final repository = ref.watch(expensesRepositoryProvider);
    // Use an admin viewer for streaming; Firestore rules enforce access.
    const viewer = ViewerContext(memberId: '', role: GroupRole.member);
    return repository.watchGroupItems(groupId, viewer);
  },
);

final expensesControllerProvider =
    StateNotifierProvider<ExpensesController, AsyncValue<void>>(
  (ref) => ExpensesController(
    repository: ref.watch(expensesRepositoryProvider),
    persistUseCase: ref.watch(persistDerivedOutputsUseCaseProvider),
    ref: ref,
  ),
);

// ── Controller ────────────────────────────────────────────────────────────────

/// Manages expense item mutations and triggers share recomputation after
/// every successful write (T067).
class ExpensesController extends StateNotifier<AsyncValue<void>> {
  final ExpensesRepository _repository;
  final PersistDerivedOutputsUseCase _persistUseCase;
  final Ref _ref;

  ExpensesController({
    required ExpensesRepository repository,
    required PersistDerivedOutputsUseCase persistUseCase,
    required Ref ref,
  })  : _repository = repository,
        _persistUseCase = persistUseCase,
        _ref = ref,
        super(const AsyncData(null));

  Future<void> addItem({
    required String groupId,
    required String title,
    required int amountMinor,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.addItem(groupId, title, amountMinor);
      await _recompute(groupId);
    });
  }

  Future<void> updateItem({
    required String groupId,
    required String itemId,
    required ExpenseItemPatch patch,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.updateItem(groupId, itemId, patch);
      await _recompute(groupId);
    });
  }

  Future<void> deleteItem({
    required String groupId,
    required String itemId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.deleteItem(groupId, itemId);
      await _recompute(groupId);
    });
  }

  /// Recompute and persist derived outputs after every mutation (T067).
  Future<void> _recompute(String groupId) async {
    final groupAsync = _ref.read(groupDetailsProvider);
    final group = groupAsync.valueOrNull;
    if (group == null) return;
    await _persistUseCase.execute(
      groupId: groupId,
      members: group.members,
    );
  }
}
