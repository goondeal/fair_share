import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/app/bootstrap/app_bootstrap.dart';
import 'package:fair_share/src/app/fair_share_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: AppBootstrap(
        child: FairShareApp(),
      ),
    ),
  );
}
