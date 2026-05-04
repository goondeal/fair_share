import 'package:uuid/uuid.dart';
import 'package:fair_share/src/features/expenses/data/firestore_expenses_api.dart';
import 'package:fair_share/src/features/expenses/domain/expenses_repository.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Firestore-backed implementation of [ExpensesRepository].
/// All Firestore SDK calls are delegated to [FirestoreExpensesApi].
class FirestoreExpensesRepository implements ExpensesRepository {
  final FirestoreExpensesApi _api;
  final String _currentMemberId;
  final _uuid = const Uuid();

  FirestoreExpensesRepository({
    required FirestoreExpensesApi api,
    required String currentMemberId,
  })  : _api = api,
        _currentMemberId = currentMemberId;

  @override
  Stream<List<ExpenseItem>> watchGroupItems(
    String groupId,
    ViewerContext viewer,
  ) =>
      _api.watchGroupItems(groupId, viewer);

  @override
  Future<void> addItem(String groupId, String title, int amountMinor) async {
    if (title.trim().isEmpty) throw ArgumentError('Title cannot be empty');
    if (amountMinor < 0) throw ArgumentError('Amount must be >= 0');
    final id = _uuid.v4();
    await _api.addItem(groupId, id, title.trim(), amountMinor, _currentMemberId);
  }

  @override
  Future<void> updateItem(
    String groupId,
    String itemId,
    ExpenseItemPatch patch,
  ) async {
    if (patch.title != null && patch.title!.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
    if (patch.amountMinor != null && patch.amountMinor! < 0) {
      throw ArgumentError('Amount must be >= 0');
    }
    await _api.updateItem(groupId, itemId, patch);
  }

  @override
  Future<void> deleteItem(String groupId, String itemId) =>
      _api.deleteItem(groupId, itemId);

  /// Exposes API method for use by [PersistDerivedOutputsUseCase].
  Future<List<ExpenseItem>> fetchActiveItems(String groupId) =>
      _api.fetchActiveItems(groupId);
}
