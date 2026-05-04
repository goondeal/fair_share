import 'package:flutter/material.dart';
import 'package:fair_share/src/features/auth/presentation/auth_screen.dart';
import 'package:fair_share/src/features/groups/presentation/groups_list_screen.dart';
import 'package:fair_share/src/features/groups/presentation/create_group_screen.dart';
import 'package:fair_share/src/features/groups/presentation/group_details_screen.dart';
import 'package:fair_share/src/features/groups/presentation/add_member_sheet.dart';

class AppRouter {
  static const String auth = '/auth';
  static const String groups = '/groups';
  static const String createGroup = '/groups/create';
  static const String groupDetails = '/groups/details';
  static const String addMember = '/groups/add-member';

  // Keep old placeholder name so existing references still compile.
  static const String createGroupPlaceholder = createGroup;

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case auth:
        return MaterialPageRoute<void>(
          builder: (_) => const AuthScreen(),
          settings: settings,
        );
      case groups:
        return MaterialPageRoute<void>(
          builder: (_) => const GroupsListScreen(),
          settings: settings,
        );
      case createGroup:
        return MaterialPageRoute<void>(
          builder: (_) => const CreateGroupScreen(),
          settings: settings,
        );
      case groupDetails:
        final groupId = settings.arguments as String;
        return MaterialPageRoute<void>(
          builder: (_) => GroupDetailsScreen(groupId: groupId),
          settings: settings,
        );
      case addMember:
        final groupId = settings.arguments as String;
        return MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Add member')),
            body: AddMemberSheet(groupId: groupId),
          ),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const UnknownRouteScreen(),
          settings: settings,
        );
    }
  }
}

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Route not found'),
      ),
    );
  }
}
