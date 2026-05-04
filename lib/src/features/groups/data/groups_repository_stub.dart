import 'dart:async';

import 'package:fair_share/src/features/groups/domain/groups_repository.dart';

class GroupsRepositoryStub implements GroupsRepository {
  final _groupsController =
      StreamController<List<GroupSummary>>.broadcast(sync: true);

  GroupsRepositoryStub() {
    _groupsController.add(const []);
  }

  @override
  Future<void> addMemberAnonymous(String groupId, String displayName) async {}

  @override
  Future<void> addMemberByContact(
    String groupId,
    String emailOrPhone,
    MemberAddMode mode,
  ) async {}

  @override
  Future<GroupSummary> createGroup(String name, String currencyCode) async {
    final group = GroupSummary(
      id: 'stub-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      currencyCode: currencyCode,
    );
    final current = await watchMyGroups('stub-user').first;
    _groupsController.add([...current, group]);
    return group;
  }

  @override
  Future<void> setMemberRole(String groupId, String memberId, GroupRole role) async {}

  @override
  Future<void> setMemberWeight(String groupId, String memberId, int weight) async {}

  @override
  Stream<GroupDetails> watchGroup(String groupId, ViewerContext viewer) {
    return Stream.value(
      const GroupDetails(id: 'stub', name: 'Group', currencyCode: 'USD'),
    );
  }

  @override
  Stream<List<GroupSummary>> watchMyGroups(String userId) {
    return _groupsController.stream;
  }
}
