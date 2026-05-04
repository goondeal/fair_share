# Quickstart: Group Expense Splitting MVP

## Prerequisites

- Flutter SDK (stable)
- Dart SDK compatible with `environment.sdk: ^3.11.1`

## Run

- Get dependencies: `flutter pub get`
- Run on a device/emulator: `flutter run`
- Run tests: `flutter test`
- Analyze: `flutter analyze`

## Backend configuration (Firebase-first)

This MVP assumes a Firebase project for authentication and storage.

- Configure Firebase per platform using the standard FlutterFire setup.
- Keep Firebase/Firestore SDK usage isolated to the `data/` layer per the project constitution.

## Payments configuration (Stripe tips)

- Provide a Stripe publishable key via an app configuration mechanism.
- Ensure payment identifiers and secrets are never logged.

## Local development notes

- Use emulator/sandbox environments for auth and payments when available.
- Verify role-based visibility with separate test users (admin vs member).

## Phase 1 notes

- After pulling Phase 1 changes, run `flutter pub get` to install Firebase/Stripe/state packages.
- The app shell now uses `FairShareApp` with shared themes and routing scaffolding.
