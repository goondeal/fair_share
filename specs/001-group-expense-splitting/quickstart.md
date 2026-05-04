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

## Firestore security rules — member/admin visibility scenarios (T101)

The rules enforce data isolation between plain members and admins at the database level.
The repository layer (T073) adds a fail-fast guard as a second line of defence.

### Recommended Firestore rules outline

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Helper: is caller a member of this group?
    function isMember(groupId) {
      return exists(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid));
    }

    // Helper: is caller an admin (admin or superAdmin)?
    function isAdmin(groupId) {
      let role = get(/databases/$(database)/documents/groups/$(groupId)/members/$(request.auth.uid)).data.role;
      return role == 'admin' || role == 'superAdmin';
    }

    match /groups/{groupId} {
      allow read, write: if isMember(groupId);

      // Expense items — any member of the group can read; admins can write.
      match /items/{itemId} {
        allow read: if isMember(groupId);
        allow write: if isAdmin(groupId);
      }

      // Per-member shares — only the owning member or an admin can read.
      match /memberShares/{docId} {
        allow read: if isAdmin(groupId)
                    || resource.data.memberId == request.auth.uid;
        allow write: if isAdmin(groupId);
      }

      // Per-member totals — only the owning member or an admin can read.
      match /memberTotals/{memberId} {
        allow read: if isAdmin(groupId) || memberId == request.auth.uid;
        allow write: if isAdmin(groupId);
      }

      // Members sub-collection.
      match /members/{memberId} {
        allow read: if isMember(groupId);
        allow write: if isAdmin(groupId);
      }

      // Invitations — admins manage; target user can resolve.
      match /invitations/{invitationId} {
        allow read, write: if isAdmin(groupId);
        allow update: if resource.data.targetEmailOrPhone == request.auth.token.email
                      || resource.data.targetEmailOrPhone == request.auth.token.phone_number;
      }
    }
  }
}
```

### Test matrix

| Scenario | Expected |
|---|---|
| Plain member reads `memberTotals/{theirId}` | ✓ Allow |
| Plain member reads `memberTotals/{otherMemberId}` | ✗ Deny |
| Plain member reads `memberShares/{theirId}_*` | ✓ Allow |
| Plain member reads `memberShares/{otherId}_*` | ✗ Deny |
| Admin reads any `memberTotals` | ✓ Allow |
| Admin reads any `memberShares` | ✓ Allow |
| Plain member writes `items/{id}` | ✗ Deny |
| Admin writes `items/{id}` | ✓ Allow |
| Plain member writes `memberTotals` | ✗ Deny |
| Unauthenticated reads any document | ✗ Deny |
