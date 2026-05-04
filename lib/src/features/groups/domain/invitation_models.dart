/// Represents a pending, accepted, declined, or expired invitation
/// to join a group via email or phone.
class InvitationModel {
  final String id;
  final String groupId;
  final String createdByMemberId;
  final String targetEmailOrPhone;
  final InvitationStatus status;
  final DateTime createdAtUtc;
  final DateTime? resolvedAtUtc;
  final String? resolvedByUserId;

  const InvitationModel({
    required this.id,
    required this.groupId,
    required this.createdByMemberId,
    required this.targetEmailOrPhone,
    required this.status,
    required this.createdAtUtc,
    this.resolvedAtUtc,
    this.resolvedByUserId,
  });
}

enum InvitationStatus { pending, accepted, declined, expired }
