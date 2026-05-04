import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/routing/app_router.dart';
import 'package:fair_share/src/app/theme/app_theme.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';
import 'package:fair_share/src/features/auth/presentation/auth_screen.dart';
import 'package:fair_share/src/features/auth/presentation/theme_settings_controller.dart';
import 'package:fair_share/src/features/groups/presentation/groups_list_screen.dart';

class FairShareApp extends ConsumerWidget {
  const FairShareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authSessionProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Fair Share',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      onGenerateRoute: AppRouter.onGenerateRoute,
      home: authState.when(
        loading: () => const _SplashScreen(),
        error: (error, stackTrace) => const AuthScreen(),
        data: (session) {
          if (session == null) {
            return const AuthScreen();
          }
          return const GroupsListScreen();
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
