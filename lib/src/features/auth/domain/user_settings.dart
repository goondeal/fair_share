import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

/// Per-user preferences that influence group management behaviour.
class UserSettings {
  /// Controls whether adding a member by contact adds them directly
  /// or sends an invitation that must be accepted first.
  final MemberAddMode memberAddMode;

  const UserSettings({
    this.memberAddMode = MemberAddMode.direct,
  });

  UserSettings copyWith({MemberAddMode? memberAddMode}) {
    return UserSettings(
      memberAddMode: memberAddMode ?? this.memberAddMode,
    );
  }
}
