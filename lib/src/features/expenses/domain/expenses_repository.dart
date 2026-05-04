abstract class ExpensesRepository {
  Stream<List<ExpenseItem>> watchGroupItems(String groupId, ViewerContext viewer);
  Future<void> addItem(String groupId, String title, int amountMinor);
  Future<void> updateItem(String groupId, String itemId, ExpenseItemPatch patch);
  Future<void> deleteItem(String groupId, String itemId);
}

class ExpenseItem {
  final String id;
  final String title;
  final int amountMinor;
  final bool isDeleted;

  const ExpenseItem({
    required this.id,
    required this.title,
    required this.amountMinor,
    required this.isDeleted,
  });
}

class ExpenseItemPatch {
  final String? title;
  final int? amountMinor;
  final bool? isDeleted;

  const ExpenseItemPatch({
    this.title,
    this.amountMinor,
    this.isDeleted,
  });
}

class ViewerContext {
  final String memberId;
  final String role;

  const ViewerContext({
    required this.memberId,
    required this.role,
  });
}
