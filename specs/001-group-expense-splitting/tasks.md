---

description: "Task list for Group Expense Splitting MVP"

---

# Tasks: Group Expense Splitting MVP

**Input**: Design documents from `/specs/001-group-expense-splitting/`
**Prerequisites**: [plan.md](plan.md) (required), [spec.md](spec.md) (required), [research.md](research.md), [data-model.md](data-model.md), [contracts/repositories.md](contracts/repositories.md)

**Tests**: Not generating new test code in this task list (no explicit TDD/test request in spec). Validation tasks include running `flutter analyze` and `flutter test`.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., [US1], [US2])
- All tasks include concrete file paths

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Establish dependencies, app shell, and folder layout.

- [ ] T001 Create feature-first folders per plan under lib/src/ (lib/src/app/, lib/src/core/, lib/src/features/) in lib/
- [ ] T002 Update app entry to use a single app widget in lib/main.dart
- [ ] T003 [P] Add core app theme scaffolding (light/dark) in lib/src/app/theme/app_theme.dart
- [ ] T004 [P] Add router/navigation scaffold in lib/src/app/routing/app_router.dart
- [ ] T005 [P] Add app-level widget shell (MaterialApp, themes, routing hook) in lib/src/app/fair_share_app.dart
- [ ] T006 Add configuration container for runtime keys/flags in lib/src/core/config/app_config.dart
- [ ] T007 [P] Add a minimal logging wrapper in lib/src/core/logging/logger.dart
- [ ] T008 Add dependencies needed for Firebase + Stripe + state management in pubspec.yaml
- [ ] T009 Configure lint rules (if needed) and keep analysis green in analysis_options.yaml
- [ ] T010 Document local run steps for this phase in specs/001-group-expense-splitting/quickstart.md
 - [X] T001 Create feature-first folders per plan under lib/src/ (lib/src/app/, lib/src/core/, lib/src/features/) in lib/
 - [X] T002 Update app entry to use a single app widget in lib/main.dart
 - [X] T003 [P] Add core app theme scaffolding (light/dark) in lib/src/app/theme/app_theme.dart
 - [X] T004 [P] Add router/navigation scaffold in lib/src/app/routing/app_router.dart
 - [X] T005 [P] Add app-level widget shell (MaterialApp, themes, routing hook) in lib/src/app/fair_share_app.dart
 - [X] T006 Add configuration container for runtime keys/flags in lib/src/core/config/app_config.dart
 - [X] T007 [P] Add a minimal logging wrapper in lib/src/core/logging/logger.dart
 - [X] T008 Add dependencies needed for Firebase + Stripe + state management in pubspec.yaml
 - [X] T009 Configure lint rules (if needed) and keep analysis green in analysis_options.yaml
 - [X] T010 Document local run steps for this phase in specs/001-group-expense-splitting/quickstart.md

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core domain/data boundaries, error model, money math, and baseline infrastructure.

**⚠️ CRITICAL**: No user story work should start until this phase is complete.

- [ ] T011 Define a shared Result/Failure model (no vendor types) in lib/src/core/errors/result.dart
- [ ] T012 [P] Define domain-safe exception mapping helpers in lib/src/core/errors/error_mapper.dart
- [ ] T013 [P] Implement Money value type (minor units) in lib/src/core/money/money.dart
- [ ] T014 Implement deterministic weighted split algorithm (reconciliation + stable tie-break) in lib/src/core/money/weighted_split.dart
- [ ] T015 Align weight invariants and validation rules (spec vs data-model) by updating specs/001-group-expense-splitting/data-model.md
- [ ] T016 Add shared ID/time helpers (UTC timestamps) in lib/src/core/types/identifiers.dart
- [ ] T017 Establish dependency injection wiring for repositories (single composition root) in lib/src/app/di/app_providers.dart
- [ ] T018 Add Firebase initialization boundary and boot sequence in lib/main.dart
- [ ] T019 Add Firebase bootstrap wrapper (e.g., ensure initialized before UI) in lib/src/app/bootstrap/app_bootstrap.dart
- [ ] T020 Add domain-level repository interfaces per contracts in lib/src/features/auth/domain/auth_repository.dart
- [ ] T021 [P] Add domain-level repository interfaces per contracts in lib/src/features/groups/domain/groups_repository.dart
- [ ] T022 [P] Add domain-level repository interfaces per contracts in lib/src/features/expenses/domain/expenses_repository.dart
- [ ] T023 [P] Add domain-level repository interfaces per contracts in lib/src/features/expenses/domain/shares_repository.dart
- [ ] T024 [P] Add domain-level repository interfaces per contracts in lib/src/features/payments/domain/pay_requests_repository.dart
- [ ] T025 [P] Add optional tipping repository interface in lib/src/features/payments/domain/payments_repository.dart
- [ ] T096 Add Firestore authorization policy baseline (admin/member visibility + write rules) in firestore.rules
- [ ] T097 [P] Add required Firestore indexes for group/member/expense queries in firestore.indexes.json
 - [X] T011 Define a shared Result/Failure model (no vendor types) in lib/src/core/errors/result.dart
 - [X] T012 [P] Define domain-safe exception mapping helpers in lib/src/core/errors/error_mapper.dart
 - [X] T013 [P] Implement Money value type (minor units) in lib/src/core/money/money.dart
 - [X] T014 Implement deterministic weighted split algorithm (reconciliation + stable tie-break) in lib/src/core/money/weighted_split.dart
 - [X] T015 Align weight invariants and validation rules (spec vs data-model) by updating specs/001-group-expense-splitting/data-model.md
 - [X] T016 Add shared ID/time helpers (UTC timestamps) in lib/src/core/types/identifiers.dart
 - [X] T017 Establish dependency injection wiring for repositories (single composition root) in lib/src/app/di/app_providers.dart
 - [X] T018 Add Firebase initialization boundary and boot sequence in lib/main.dart
 - [X] T019 Add Firebase bootstrap wrapper (e.g., ensure initialized before UI) in lib/src/app/bootstrap/app_bootstrap.dart
 - [X] T020 Add domain-level repository interfaces per contracts in lib/src/features/auth/domain/auth_repository.dart
 - [X] T021 [P] Add domain-level repository interfaces per contracts in lib/src/features/groups/domain/groups_repository.dart
 - [X] T022 [P] Add domain-level repository interfaces per contracts in lib/src/features/expenses/domain/expenses_repository.dart
 - [X] T023 [P] Add domain-level repository interfaces per contracts in lib/src/features/expenses/domain/shares_repository.dart
 - [X] T024 [P] Add domain-level repository interfaces per contracts in lib/src/features/payments/domain/pay_requests_repository.dart
 - [X] T025 [P] Add optional tipping repository interface in lib/src/features/payments/domain/payments_repository.dart
 - [X] T096 Add Firestore authorization policy baseline (admin/member visibility + write rules) in firestore.rules
 - [X] T097 [P] Add required Firestore indexes for group/member/expense queries in firestore.indexes.json

**Checkpoint**: Foundation ready — UI/features can be built without leaking vendor SDK types into domain.

---

## Phase 3: User Story 1 - Account access & group list (Priority: P1) 🎯 MVP

**Goal**: User can sign up/sign in and see a groups list (or empty state).

**Independent Test**: With a fresh install, sign in and see a groups screen rendering correctly for “no groups” and “some groups”.

- [X] T026 [P] [US1] Create auth domain entities (session/user) in lib/src/features/auth/domain/auth_models.dart
- [X] T027 [US1] Implement auth use-cases (sign-in/out, watch auth state) in lib/src/features/auth/domain/auth_use_cases.dart
- [X] T028 [P] [US1] Create FirebaseAuth API adapter (SDK boundary) in lib/src/features/auth/data/firebase_auth_api.dart
- [X] T029 [US1] Implement AuthRepository (data layer) using FirebaseAuth API in lib/src/features/auth/data/firebase_auth_repository.dart
- [X] T098 [US1] Implement phone verification sign-in flow in lib/src/features/auth/data/firebase_auth_repository.dart
- [X] T099 [US1] Implement Google sign-in flow in lib/src/features/auth/data/firebase_auth_repository.dart
- [X] T030 [P] [US1] Create authentication screens (sign-in + sign-up entry) in lib/src/features/auth/presentation/auth_screen.dart
- [X] T031 [US1] Add auth state controller (presentation layer) in lib/src/features/auth/presentation/auth_controller.dart
- [X] T100 [US1] Add auth UI actions for email/password, phone, and Google methods in lib/src/features/auth/presentation/auth_screen.dart
- [X] T032 [US1] Wire auth routes to router in lib/src/app/routing/app_router.dart
- [X] T033 [P] [US1] Create groups list screen UI with empty/loading/error states in lib/src/features/groups/presentation/groups_list_screen.dart
- [X] T034 [US1] Create GroupsRepository stub (domain-safe fake impl until US2 data exists) in lib/src/features/groups/data/groups_repository_stub.dart
- [X] T035 [US1] Implement “watch my groups” state controller in lib/src/features/groups/presentation/groups_list_controller.dart
- [X] T036 [US1] Enforce session-driven navigation (auth → groups; sign-out → auth) in lib/src/app/fair_share_app.dart
- [X] T037 [US1] Add accessible UI states (buttons, labels, focus order) for auth + group list in lib/src/features/auth/presentation/auth_screen.dart
- [X] T038 [US1] Add “Create group” CTA (route placeholder) in lib/src/features/groups/presentation/groups_list_screen.dart

**Checkpoint**: US1 delivers a working app shell with authentication and groups list UI.

---

## Phase 4: User Story 2 - Create a group and add members (Priority: P1)

**Goal**: Create groups; creator becomes super admin; admins can add/promote members (linked or anonymous); support direct vs invitation mode.

**Independent Test**: As a signed-in user, create a group, add a named member, add a member by contact, and promote a member to admin.

- [X] T039 [P] [US2] Add group domain entities (Group, GroupMember, roles) in lib/src/features/groups/domain/group_models.dart
- [X] T040 [US2] Add groups use-cases (create group, add member, set role/weight) in lib/src/features/groups/domain/groups_use_cases.dart
- [X] T041 [P] [US2] Define invitation domain models (Invitation, add-mode) in lib/src/features/groups/domain/invitation_models.dart
- [X] T042 [US2] Add user settings domain model for member add mode in lib/src/features/auth/domain/user_settings.dart
- [X] T043 [P] [US2] Create Firestore Groups API adapter (SDK boundary) in lib/src/features/groups/data/firestore_groups_api.dart
- [X] T044 [P] [US2] Create Firestore Invitations API adapter (SDK boundary) in lib/src/features/groups/data/firestore_invitations_api.dart
- [X] T045 [US2] Implement GroupsRepository using Firestore APIs in lib/src/features/groups/data/firestore_groups_repository.dart
- [X] T046 [US2] Add group details screen shell (tabs/sections for members + expenses later) in lib/src/features/groups/presentation/group_details_screen.dart
- [X] T047 [US2] Implement create-group UI (dialog/screen) in lib/src/features/groups/presentation/create_group_screen.dart
- [X] T048 [US2] Implement group members list UI (role badges, weights) in lib/src/features/groups/presentation/group_members_section.dart
- [X] T049 [US2] Implement add-member UI (contact vs anonymous) in lib/src/features/groups/presentation/add_member_sheet.dart
- [X] T050 [US2] Implement promote-to-admin UI action (super admin only) in lib/src/features/groups/presentation/member_actions.dart
- [X] T051 [US2] Implement member weight editor (default 1) in lib/src/features/groups/presentation/member_weight_editor.dart
- [X] T052 [US2] Add controller/state for group details and membership actions in lib/src/features/groups/presentation/group_details_controller.dart
- [X] T053 [US2] Wire create-group and group-details routes in lib/src/app/routing/app_router.dart

**Checkpoint**: US2 enables real groups with membership and role management.

---

## Phase 5: User Story 3 - Add expenses and compute weighted shares (Priority: P1)

**Goal**: Admins manage expense items; app computes deterministic weighted shares; totals reconcile.

**Independent Test**: In a group with 3 members, add items and change weights; verify totals reconcile and update promptly.

- [X] T054 [P] [US3] Add expense domain entities (ExpenseItem) in lib/src/features/expenses/domain/expense_models.dart
- [X] T055 [P] [US3] Add derived models (MemberShare, MemberTotals) in lib/src/features/expenses/domain/share_models.dart
- [X] T056 [US3] Implement calculation use-case (weights + rounding + reconciliation) in lib/src/features/expenses/domain/calculate_shares_use_case.dart
- [X] T057 [P] [US3] Create Firestore Expenses API adapter (SDK boundary) in lib/src/features/expenses/data/firestore_expenses_api.dart
- [X] T058 [P] [US3] Create Firestore Derived Shares API adapter (SDK boundary) in lib/src/features/expenses/data/firestore_shares_api.dart
- [X] T059 [US3] Implement ExpensesRepository using Firestore APIs in lib/src/features/expenses/data/firestore_expenses_repository.dart
- [X] T060 [US3] Implement SharesRepository using Firestore APIs (member-scoped reads) in lib/src/features/expenses/data/firestore_shares_repository.dart
- [X] T061 [US3] Implement “write derived outputs” workflow for admins (persist per-member shares/totals) in lib/src/features/expenses/domain/persist_derived_outputs_use_case.dart
- [X] T062 [US3] Update Groups DI wiring to use real Expenses/Shares repos in lib/src/app/di/app_providers.dart
- [X] T063 [US3] Build expenses section UI shell in lib/src/features/expenses/presentation/expenses_section.dart
- [X] T064 [US3] Implement add/edit/delete item UI in lib/src/features/expenses/presentation/edit_expense_item_sheet.dart
- [X] T065 [US3] Implement expenses controller (admin actions + stream subscriptions) in lib/src/features/expenses/presentation/expenses_controller.dart
- [X] T066 [US3] Show admin breakdown view (group-wide totals) in lib/src/features/expenses/presentation/admin_breakdown_section.dart
- [X] T067 [US3] Ensure expense mutations trigger recomputation + persistence of derived outputs in lib/src/features/expenses/presentation/expenses_controller.dart

**Checkpoint**: US3 delivers the core value: accurate weighted splitting with fast updates.

---

## Phase 6: User Story 4 - Member view: my shares and totals (Priority: P2)

**Goal**: Members can only see their own shares and totals (owed/paid/left), not other members’ details.

**Independent Test**: Sign in as a non-admin member and verify you can see your totals but cannot access admin breakdown.

- [X] T068 [US4] Add member-context model for authorization-aware views in lib/src/features/groups/domain/viewer_context.dart
- [X] T069 [US4] Implement member totals UI section in lib/src/features/expenses/presentation/member_totals_section.dart
- [X] T070 [US4] Implement member shares list UI (per-item view) in lib/src/features/expenses/presentation/member_shares_section.dart
- [X] T071 [US4] Implement member view controller (subscribe to member-scoped streams) in lib/src/features/expenses/presentation/member_shares_controller.dart
- [X] T072 [US4] Hide/disable admin-only sections for non-admin viewers in lib/src/features/groups/presentation/group_details_screen.dart
- [X] T073 [US4] Enforce admin-only data access by repository guardrails (fail fast) in lib/src/features/expenses/data/firestore_shares_repository.dart
- [X] T101 [US4] Validate Firestore rules against member/admin visibility scenarios in specs/001-group-expense-splitting/quickstart.md

**Checkpoint**: US4 ensures privacy and a clear member experience.

---

## Phase 7: User Story 5 - Pay requests with admin approval (Priority: P2)

**Goal**: Members submit pay requests; admins approve/reject; totals update only after approval.

**Independent Test**: Submit a pay request as member; approve as admin; verify member totals reflect the approved payment.

- [X] T074 [P] [US5] Add PayRequest domain model and status enum in lib/src/features/payments/domain/pay_request_models.dart
- [X] T075 [US5] Add pay request use-cases (create, approve, reject) in lib/src/features/payments/domain/pay_request_use_cases.dart
- [X] T076 [P] [US5] Create Firestore PayRequests API adapter (SDK boundary) in lib/src/features/payments/data/firestore_pay_requests_api.dart
- [X] T077 [US5] Implement PayRequestsRepository using Firestore API in lib/src/features/payments/data/firestore_pay_requests_repository.dart
- [X] T078 [US5] Implement “apply approved pay request to totals” use-case in lib/src/features/expenses/domain/apply_payment_event_use_case.dart
- [X] T079 [US5] Implement member pay request creation UI in lib/src/features/payments/presentation/create_pay_request_sheet.dart
- [X] T080 [US5] Implement admin pending requests UI in lib/src/features/payments/presentation/pending_pay_requests_section.dart
- [X] T081 [US5] Implement pay requests controller (member + admin views) in lib/src/features/payments/presentation/pay_requests_controller.dart
- [X] T082 [US5] Wire pay requests UI into group details screen in lib/src/features/groups/presentation/group_details_screen.dart
- [X] T083 [US5] Ensure totals update occurs only after approval (no pending impact) in lib/src/features/expenses/domain/apply_payment_event_use_case.dart

**Checkpoint**: US5 delivers approval workflow and balances correctness.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Accessibility, responsiveness, error handling consistency, and operational readiness.

- [X] T084 [P] Add consistent loading/error empty-state widgets in lib/src/app/widgets/async_state_widgets.dart
- [X] T085 Add centralized user-facing error messages mapping in lib/src/core/errors/error_messages.dart
- [X] T086 Add responsive layout helpers for phone/tablet/web in lib/src/app/layout/responsive.dart
- [X] T087 Ensure all money displays use a single formatter in lib/src/core/money/money_format.dart
- [X] T088 Add theme toggle persistence (light/dark) in lib/src/features/auth/presentation/theme_settings_controller.dart
- [X] T089 Add minimal Stripe tips flow contract placeholder UI in lib/src/features/payments/presentation/tip_screen.dart
- [X] T090 Add basic Stripe integration boundary (SDK wrapper) in lib/src/features/payments/data/stripe_payments_api.dart
- [X] T091 Implement PaymentsRepository (tips only) in lib/src/features/payments/data/stripe_payments_repository.dart
- [X] T092 Add a manual smoke-checklist section (auth → groups → group details) in specs/001-group-expense-splitting/quickstart.md
- [X] T093 Run static analysis and keep it clean (fix findings) in analysis_options.yaml
- [X] T094 Run automated tests and keep them passing (document any changes) in test/widget_test.dart
- [X] T095 Update quickstart with any new setup steps (Firebase/Stripe keys) in specs/001-group-expense-splitting/quickstart.md
- [X] T102 Add release-readiness checklist for auth providers and security rules in specs/001-group-expense-splitting/quickstart.md

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately.
- **Foundational (Phase 2)**: Depends on Phase 1 — blocks all user stories.
- **User Stories (Phase 3–7)**: Depend on Phase 2. US1–US3 are P1 and should be built first.
- **Polish (Phase 8)**: Can start after core flows exist; best after US1–US5.

### User Story Dependencies

- **US1 (P1)**: Requires foundational auth/repo boundaries; otherwise independent.
- **US2 (P1)**: Builds on US1 session + navigation.
- **US3 (P1)**: Requires US2 group + members.
- **US4 (P2)**: Requires US3 derived shares/totals to exist.
- **US5 (P2)**: Requires US4 totals to be meaningful and US2 roles to enforce approvals.

### Parallel Opportunities

- Many domain model/interface tasks in Phases 1–2 are marked [P].
- Within each user story, domain models + API adapters can often be done in parallel.

---

## Parallel Example: User Story 2

Example parallel work items (not additional tasks):

```text
UI track: lib/src/features/groups/presentation/create_group_screen.dart
Data track: lib/src/features/groups/data/firestore_groups_api.dart
Components track: lib/src/features/groups/presentation/group_members_section.dart
```

---

## Implementation Strategy

### MVP First (US1 Only)

- Complete Phase 1 → Phase 2 → US1 tasks (T026–T038).
- Validate the US1 independent test (auth + groups list/empty state).

### Incremental Delivery

- Add US2 → validate group creation + membership.
- Add US3 → validate weighted splitting and reconciliation.
- Add US4 → validate member privacy view.
- Add US5 → validate approval workflow.
