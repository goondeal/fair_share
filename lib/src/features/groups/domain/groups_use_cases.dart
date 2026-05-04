import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Domain use-cases for group and membership management.
/// All business logic lives here; no vendor SDK types allowed.
class GroupsUseCases {
  final GroupsRepository _repository;

  const GroupsUseCases(this._repository);

  // ── Group ────────────────────────────────────────────────────

  /// Returns a real-time stream of group summaries the [userId] belongs to.
  Stream<List<GroupSummary>> watchMyGroups(String userId) =>
      _repository.watchMyGroups(userId);

  /// Creates a new group. The calling user becomes super admin.
  Future<GroupSummary> createGroup({
    required String name,
    required String currencyCode,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Group name must not be empty');
    }
    if (currencyCode.trim().length != 3) {
      throw ArgumentError.value(
        currencyCode,
        'currencyCode',
        'Currency code must be a 3-letter ISO 4217 code',
      );
    }
    return _repository.createGroup(name.trim(), currencyCode.toUpperCase());
  }

  /// Watches details (including member list) for a specific group.
  Stream<GroupDetails> watchGroup(String groupId, ViewerContext viewer) =>
      _repository.watchGroup(groupId, viewer);

  // ── Members ──────────────────────────────────────────────────

  /// Adds a known user by email or phone. Behaviour (direct vs invite) is
  /// controlled by [mode] sourced from the acting user's [UserSettings].
  Future<void> addMemberByContact({
    required String groupId,
    required String emailOrPhone,
    required MemberAddMode mode,
  }) {
    if (emailOrPhone.trim().isEmpty) {
      throw ArgumentError.value(
        emailOrPhone,
        'emailOrPhone',
        'Contact must not be empty',
      );
    }
    return _repository.addMemberByContact(groupId, emailOrPhone.trim(), mode);
  }

  /// Adds an anonymous participant known only by a display name.
  Future<void> addMemberAnonymous({
    required String groupId,
    required String displayName,
  }) {
    if (displayName.trim().isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'Display name must not be empty',
      );
    }
    return _repository.addMemberAnonymous(groupId, displayName.trim());
  }

  /// Promotes or demotes a member's role. Only super admins may call this
  /// from the UI; repository-level guards enforce the invariant.
  Future<void> setMemberRole({
    required String groupId,
    required String memberId,
    required GroupRole role,
  }) =>
      _repository.setMemberRole(groupId, memberId, role);

  /// Sets a member's expense weight. Must be >= 1 (enforced here to keep
  /// validation in the domain layer).
  Future<void> setMemberWeight({
    required String groupId,
    required String memberId,
    required int weight,
  }) {
    if (weight < 1) {
      throw ArgumentError.value(weight, 'weight', 'Weight must be >= 1');
    }
    return _repository.setMemberWeight(groupId, memberId, weight);
  }
}
