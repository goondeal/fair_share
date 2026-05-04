import 'package:flutter/material.dart';
import 'package:fair_share/src/features/auth/presentation/auth_screen.dart';
import 'package:fair_share/src/features/groups/presentation/groups_list_screen.dart';

class AppRouter {
  static const String auth = '/auth';
  static const String groups = '/groups';
  static const String createGroupPlaceholder = '/groups/create';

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
      case createGroupPlaceholder:
        return MaterialPageRoute<void>(
          builder: (_) => const CreateGroupPlaceholderScreen(),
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

class CreateGroupPlaceholderScreen extends StatelessWidget {
  const CreateGroupPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create group')),
      body: const Center(
        child: Text('Create group screen comes in US2'),
      ),
    );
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
