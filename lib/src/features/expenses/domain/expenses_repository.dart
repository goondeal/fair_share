import 'package:fair_share/src/features/expenses/domain/expense_models.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

export 'package:fair_share/src/features/expenses/domain/expense_models.dart';

abstract class ExpensesRepository {
  Stream<List<ExpenseItem>> watchGroupItems(String groupId, ViewerContext viewer);
  Future<void> addItem(String groupId, String title, int amountMinor);
  Future<void> updateItem(String groupId, String itemId, ExpenseItemPatch patch);
  Future<void> deleteItem(String groupId, String itemId);
}
