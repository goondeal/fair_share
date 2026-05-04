/// Status lifecycle for a pay request.
/// Totals are updated only on [approved] — never on [pending] (T083).
enum PayRequestStatus { pending, approved, rejected }

/// A member's request to record a payment against their balance.
class PayRequestModel {
  final String id;
  final String groupId;
  final String requestedByMemberId;

  /// Amount in minor currency units (e.g. cents). Always > 0.
  final int amountMinor;
  final String? note;
  final PayRequestStatus status;
  final DateTime createdAtUtc;

  /// Admin who reviewed the request (null while pending).
  final String? reviewedByMemberId;
  final DateTime? reviewedAtUtc;

  const PayRequestModel({
    required this.id,
    required this.groupId,
    required this.requestedByMemberId,
    required this.amountMinor,
    required this.status,
    required this.createdAtUtc,
    this.note,
    this.reviewedByMemberId,
    this.reviewedAtUtc,
  });

  PayRequestModel copyWith({
    PayRequestStatus? status,
    String? reviewedByMemberId,
    DateTime? reviewedAtUtc,
  }) {
    return PayRequestModel(
      id: id,
      groupId: groupId,
      requestedByMemberId: requestedByMemberId,
      amountMinor: amountMinor,
      note: note,
      status: status ?? this.status,
      createdAtUtc: createdAtUtc,
      reviewedByMemberId: reviewedByMemberId ?? this.reviewedByMemberId,
      reviewedAtUtc: reviewedAtUtc ?? this.reviewedAtUtc,
    );
  }

  bool get isPending => status == PayRequestStatus.pending;
  bool get isApproved => status == PayRequestStatus.approved;
  bool get isRejected => status == PayRequestStatus.rejected;
}
