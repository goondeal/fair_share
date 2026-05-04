/// Domain model for an expense item inside a group.
class ExpenseItem {
  final String id;
  final String groupId;
  final String title;

  /// Amount in minor currency units (e.g. cents). Always >= 0.
  final int amountMinor;

  final String createdByMemberId;
  final DateTime createdAtUtc;
  final DateTime? updatedAtUtc;
  final bool isDeleted;

  const ExpenseItem({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amountMinor,
    required this.createdByMemberId,
    required this.createdAtUtc,
    this.updatedAtUtc,
    this.isDeleted = false,
  });

  ExpenseItem copyWith({
    String? title,
    int? amountMinor,
    DateTime? updatedAtUtc,
    bool? isDeleted,
  }) {
    return ExpenseItem(
      id: id,
      groupId: groupId,
      title: title ?? this.title,
      amountMinor: amountMinor ?? this.amountMinor,
      createdByMemberId: createdByMemberId,
      createdAtUtc: createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}

/// Partial update applied to an existing [ExpenseItem].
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
