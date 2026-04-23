# Contracts: Repository Interfaces (MVP)

**Purpose**: Define the app-internal contracts between `domain` and `data` layers.

These are conceptual contracts; concrete signatures live in code. Vendor SDK types must not cross these boundaries.

## AuthRepository

Responsibilities:
- Sign up / sign in via supported methods
- Expose the current auth session state

Operations:
- `signUpWithEmail(email, password)`
- `signInWithEmail(email, password)`
- `signInWithPhone(phone, verificationFlow)`
- `signInWithGoogle()`
- `signOut()`
- `watchAuthState()` → stream of signed-in user / signed-out

## GroupsRepository

Responsibilities:
- Group CRUD and membership/role management

Operations:
- `watchMyGroups(userId)`
- `createGroup(name, currencyCode)`
- `watchGroup(groupId, viewerContext)`
- `addMemberByContact(groupId, emailOrPhone, mode)`
- `addMemberAnonymous(groupId, displayName)`
- `setMemberRole(groupId, memberId, role)`
- `setMemberWeight(groupId, memberId, weight)`

## ExpensesRepository

Responsibilities:
- Manage expense items and trigger recalculation downstream

Operations:
- `watchGroupItems(groupId, viewerContext)`
- `addItem(groupId, title, amountMinor)`
- `updateItem(groupId, itemId, patch)`
- `deleteItem(groupId, itemId)`

## SharesRepository

Responsibilities:
- Provide member-authorized views of shares and totals

Operations:
- `watchMyShares(groupId, memberId)`
- `watchMyTotals(groupId, memberId)`
- `watchAdminBreakdown(groupId)` (admin-only)

## PayRequestsRepository

Responsibilities:
- Create pay requests; admin review workflow

Operations:
- `createPayRequest(groupId, memberId, amountMinor, note?)`
- `watchMyPayRequests(groupId, memberId)`
- `watchPendingPayRequests(groupId)` (admin-only)
- `approvePayRequest(groupId, requestId)`
- `rejectPayRequest(groupId, requestId, reason?)`

## PaymentsRepository (tips)

Responsibilities:
- Optional tipping flow, isolated from balances

Operations:
- `createTipIntent(amountMinor, currencyCode)`
- `confirmTip(paymentMethod)`
- `watchTipStatus(tipId)`
