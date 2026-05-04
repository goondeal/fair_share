import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class AppBootstrap extends StatelessWidget {
  final Widget child;

  const AppBootstrap({
    super.key,
    required this.child,
  });

  Future<void> _initialize() async {
    await Firebase.initializeApp();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initialize(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return child;
        }

        if (snapshot.hasError) {
          return const Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: Text('Failed to start app'),
            ),
          );
        }

        return const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
