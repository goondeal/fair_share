import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fair_share/src/features/expenses/domain/expense_models.dart';
import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Firestore SDK boundary for expense items.
/// Firestore path: groups/{groupId}/items/{itemId}
///
/// Only this class may import cloud_firestore for expense item data.
class FirestoreExpensesApi {
  final FirebaseFirestore _firestore;

  FirestoreExpensesApi(this._firestore);

  CollectionReference<Map<String, dynamic>> _items(String groupId) =>
      _firestore.collection('groups').doc(groupId).collection('items');

  Stream<List<ExpenseItem>> watchGroupItems(
    String groupId,
    ViewerContext viewer,
  ) {
    return _items(groupId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('createdAtUtc', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(_docToItem).toList());
  }

  Future<void> addItem(
    String groupId,
    String itemId,
    String title,
    int amountMinor,
    String createdByMemberId,
  ) async {
    final now = DateTime.now().toUtc();
    await _items(groupId).doc(itemId).set({
      'id': itemId,
      'groupId': groupId,
      'title': title,
      'amountMinor': amountMinor,
      'createdByMemberId': createdByMemberId,
      'createdAtUtc': now.toIso8601String(),
      'updatedAtUtc': null,
      'isDeleted': false,
    });
  }

  Future<void> updateItem(
    String groupId,
    String itemId,
    ExpenseItemPatch patch,
  ) async {
    final updates = <String, dynamic>{
      'updatedAtUtc': DateTime.now().toUtc().toIso8601String(),
    };
    if (patch.title != null) updates['title'] = patch.title;
    if (patch.amountMinor != null) updates['amountMinor'] = patch.amountMinor;
    if (patch.isDeleted != null) updates['isDeleted'] = patch.isDeleted;
    await _items(groupId).doc(itemId).update(updates);
  }

  Future<void> deleteItem(String groupId, String itemId) async {
    await _items(groupId).doc(itemId).update({
      'isDeleted': true,
      'updatedAtUtc': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Fetch a snapshot of all non-deleted items (used for recomputation).
  Future<List<ExpenseItem>> fetchActiveItems(String groupId) async {
    final snap = await _items(groupId)
        .where('isDeleted', isEqualTo: false)
        .get();
    return snap.docs.map(_docToItem).toList();
  }

  ExpenseItem _docToItem(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ExpenseItem(
      id: data['id'] as String,
      groupId: data['groupId'] as String,
      title: data['title'] as String,
      amountMinor: (data['amountMinor'] as num).toInt(),
      createdByMemberId: data['createdByMemberId'] as String,
      createdAtUtc: DateTime.parse(data['createdAtUtc'] as String),
      updatedAtUtc: data['updatedAtUtc'] != null
          ? DateTime.parse(data['updatedAtUtc'] as String)
          : null,
      isDeleted: (data['isDeleted'] as bool?) ?? false,
    );
  }
}
