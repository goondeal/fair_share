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

---

## Firebase & Stripe configuration (T095)

### Firebase setup

1. Create a Firebase project at https://console.firebase.google.com.
2. Enable **Email/Password**, **Phone**, and **Google** sign-in methods under Authentication → Sign-in method.
3. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
4. Run `flutterfire configure` from the repo root — this generates `lib/firebase_options.dart`.
5. In `lib/src/app/bootstrap/app_bootstrap.dart` call:
   ```dart
   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
   ```
6. Deploy the Firestore security rules from the outline above using:
   ```
   firebase deploy --only firestore:rules
   ```
7. Deploy Firestore indexes (composite queries on `createdAtUtc` + `status` etc.):
   ```
   firebase deploy --only firestore:indexes
   ```

### Stripe setup (tips only)

1. Obtain a Stripe publishable key from https://dashboard.stripe.com/apikeys.
2. Initialise the Stripe SDK in bootstrap **before** `runApp`:
   ```dart
   Stripe.publishableKey = 'pk_test_...';
   ```
3. Store the key via an environment variable or `--dart-define`; **never commit it** to source control.
4. Implement the `createTipIntent` server-side endpoint (Firebase Functions or similar) and replace the stub in `lib/src/features/payments/data/stripe_payments_api.dart`.
5. For Android add the following to `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <activity android:name="com.stripe.android.paymentsheet.PaymentSheetActivity" />
   ```

---

## Manual smoke checklist (T092)

Run through this checklist on a real device or emulator after each significant change.

### Auth flow
- [ ] App opens → sign-in screen shown (unauthenticated)
- [ ] Sign up with email creates an account and navigates to groups list
- [ ] Sign in with existing email/password works
- [ ] Sign out returns to sign-in screen
- [ ] Invalid credentials show a user-friendly error message

### Groups list (US1)
- [ ] Groups list shows empty state when no groups exist
- [ ] FAB opens create-group screen

### Create group & members (US2)
- [ ] Create group with name + currency code → appears in list
- [ ] Tap group → group details screen loads with member list
- [ ] Add anonymous member → appears with correct weight (1)
- [ ] Add member by contact (email) → invitation/direct add works per settings
- [ ] Promote member to admin (as super admin)
- [ ] Change member weight → weight updates immediately

### Expenses (US3)
- [ ] Admin adds expense item → appears in list
- [ ] Admin edits expense item → change reflected
- [ ] Admin deletes expense item → item removed, totals recalculate
- [ ] Admin breakdown section shows correct owed/paid/left per member

### Member view (US4)
- [ ] Non-admin member sees only their own totals (not admin breakdown)
- [ ] Non-admin sees per-item share list
- [ ] Cannot access admin actions (add item, delete, promote, etc.)

### Pay requests (US5)
- [ ] Member submits pay request with valid amount → appears in admin pending list
- [ ] Admin approves → member totals update (paid increases, left decreases)
- [ ] Admin rejects → request disappears from pending list, totals unchanged
- [ ] Pending request has zero impact on totals before approval

### Theme
- [ ] Toggle between light / dark / system theme persists across restarts

---

## Release-readiness checklist (T102)

### Auth providers
- [ ] Email/password sign-in enabled in Firebase console
- [ ] Phone auth enabled and verified (Android SHA-1 / iOS APNs configured)
- [ ] Google sign-in enabled; OAuth client IDs configured per platform
- [ ] Anonymous auth **disabled** unless explicitly needed
- [ ] Firebase App Check enabled for production builds

### Firestore security rules
- [ ] Rules deployed to production project (`firebase deploy --only firestore:rules`)
- [ ] All read paths require authenticated user (`request.auth != null`)
- [ ] Members can only read their own `memberShares` / `memberTotals`
- [ ] Only admins can write expense items and update member roles
- [ ] Firestore emulator test suite passes against the deployed rules

### Secrets & keys
- [ ] No API keys, client secrets, or publishable keys committed to git
- [ ] Stripe publishable key is injected via `--dart-define` or CI secret
- [ ] Firebase `google-services.json` / `GoogleService-Info.plist` are in `.gitignore`
- [ ] Stripe server-side endpoint is deployed and secured (not the stub)

### Pre-release
- [ ] `flutter analyze` passes with zero issues
- [ ] `flutter test` passes
- [ ] App version and build number bumped in `pubspec.yaml`
- [ ] ProGuard / R8 rules verified for Android release build
- [ ] iOS release archive builds without signing errors
