# Fair Share Constitution
<!-- Project constitution: architecture, quality, and governance rules -->

## Core Principles

### I. Clean Architecture Boundaries
<!-- Example: I. Library-First -->
- Separate code into `presentation` (Flutter UI/state), `domain` (entities/use-cases), and `data` (implementations).
- `domain` is pure Dart: no Flutter, no Firebase, no Stripe SDK, no platform channels.
- Dependencies point inward: `presentation` → `domain`, `data` → `domain`, never the reverse.
- Each feature (auth, groups, expenses, settlements, payments) owns its models/use-cases and exposes only what the app needs.
- Cross-cutting utilities live in `core` and must not leak vendor types.
<!-- Example: Every feature starts as a standalone library; Libraries must be self-contained, independently testable, documented; Clear purpose required - no organizational-only libraries -->

### II. Provider-Agnostic Data Access (API + Repository)
<!-- Example: II. CLI Interface -->
- `domain` defines repository interfaces (e.g., `GroupsRepository`, `ExpensesRepository`, `AuthRepository`, `PaymentsRepository`).
- `data` implements those interfaces using an API layer (e.g., `FirestoreGroupsApi`, `FirebaseAuthApi`, `StripePaymentsApi`).
- No screen, widget, controller, or use-case may call Firestore/Auth/Stripe SDKs directly.
- API layer is responsible for:
	- translating between vendor DTOs and app DTOs
	- mapping vendor errors to app-level failures
	- applying pagination/queries/transactions atomically
- Replacing Firebase/Firestore later must be feasible by swapping `data` implementations without touching `domain` logic.
<!-- Example: Every library exposes functionality via CLI; Text in/out protocol: stdin/args → stdout, errors → stderr; Support JSON + human-readable formats -->

### III. Security, Privacy, and Least Privilege
<!-- Example: III. Test-First (NON-NEGOTIABLE) -->
- Authentication supports email/password, phone, and Google via a single `AuthRepository` contract; UI must not depend on provider-specific flows beyond what the contract exposes.
- Treat all user/group/expense data as sensitive:
	- never log secrets, tokens, phone numbers, or payment identifiers
	- minimize PII stored in the database
- Authorization is enforced server-side (e.g., Firestore Security Rules / future backend policies), not only in UI.
- Role-based visibility is enforced by policy, not UI conventions:
	- group admins can access group-wide totals and member breakdowns
	- members can access only their own shares and totals
- Payment flows must keep the app out of PCI scope where possible (use Stripe-supported client flows; never store raw card details).
- Any new backend capability requires an explicit threat model note (what data, who can read/write, how access is validated).
<!-- Example: TDD mandatory: Tests written → User approved → Tests fail → Then implement; Red-Green-Refactor cycle strictly enforced -->

### IV. Correct Money Math and Auditability
<!-- Example: IV. Integration Testing -->
- All monetary values are represented and stored in minor units (e.g., cents) as integers; no floating-point math for money.
- Splits are deterministic and reproducible:
	- weighted shares default to weight = 1
	- rounding rules are explicit and stable across platforms
	- totals always reconcile: sum(memberShares) == itemTotal
- Every state transition that affects balances (add item, edit item, approve payment request, mark paid) is traceable.
- Member totals are consistent and explainable (total owed, total paid, amount left) and derived from the same source-of-truth events.
- Domain use-cases own the calculation logic; data layer only persists inputs/outputs.
<!-- Example: Focus areas requiring integration tests: New library contract tests, Contract changes, Inter-service communication, Shared schemas -->

### V. Simplicity, Maintainability, and Observability
<!-- Example: V. Observability, VI. Versioning & Breaking Changes, VII. Simplicity -->
- Prefer the simplest implementation that satisfies the current flow; avoid speculative abstractions beyond the repository/API boundary.
- Use a consistent error model across the app (typed failures/results) so UI can render actionable messages.
- Log business events at feature boundaries (e.g., “group created”, “payment request submitted/approved”) without exposing sensitive data.
- Configuration (Firebase project, Stripe publishable key, environment flags) is centralized and injectable.
- Public contracts (repository interfaces, DTOs, use-case inputs/outputs) are versioned carefully; breaking changes require a migration plan.
<!-- Example: Text I/O ensures debuggability; Structured logging required; Or: MAJOR.MINOR.BUILD format; Or: Start simple, YAGNI principles -->

## Additional Constraints
<!-- Example: Additional Constraints, Security Requirements, Performance Standards, etc. -->

- UI/UX functional requirement:
	- the application must provide a clean, beautiful, modern, simple-to-use UI
	- the UI must remain consistent across platforms and accessible (readable typography, clear states, and usable touch targets)
- Supported platforms: Android, iOS, Web, Windows, macOS, Linux (no platform-specific logic in `domain`).
- Backend is Firebase-first, but not Firebase-dependent:
	- vendor SDK imports must stay in `data` (and platform folders when needed)
	- `domain` may only depend on pure Dart packages
- Data modeling constraints:
	- store timestamps in UTC
	- prefer immutable domain entities
	- avoid duplicating derived totals unless necessary for performance; if stored, document the source-of-truth and recomputation rules
- Network resilience:
	- handle offline/slow network gracefully with explicit loading/error states
	- never assume writes succeed; reflect pending/failed operations in UI state
- Payments:
	- tips payments are optional and isolated behind `PaymentsRepository`
	- Stripe integration must be replaceable (no Stripe types cross the repository boundary)
<!-- Example: Technology stack requirements, compliance standards, deployment policies, etc. -->

## Development Workflow
<!-- Example: Development Workflow, Review Process, Quality Gates, etc. -->

- For any new feature/change:
	- define/update domain contracts first (entities + repository interfaces + use-cases)
	- implement data layer behind those contracts
	- implement presentation last
- Testing expectations:
	- unit tests for domain calculations (weights, rounding, totals reconciliation)
	- contract tests for repository implementations using fake/in-memory APIs where possible
	- integration tests around Firebase/Stripe only when needed and isolated to `data`
- Quality gates (must pass before merge): `flutter analyze`, `flutter test`.
- Code review checks:
	- no vendor SDK types leaking into `domain` or `presentation`
	- authorization assumptions documented (admin vs member permissions)
	- money math changes include tests for edge cases
<!-- Example: Code review requirements, testing gates, deployment approval process, etc. -->

## Governance
<!-- Example: Constitution supersedes all other practices; Amendments require documentation, approval, migration plan -->

- This constitution overrides local conventions when they conflict.
- Any change that crosses a boundary (domain ↔ data ↔ presentation), changes repository contracts, or introduces a new provider requires:
	- a short design note in the PR description (what changes, why, migration impact)
	- explicit review focusing on boundary integrity and data/security implications
- Firebase/Firestore/Stripe are implementation details:
	- direct usage outside `data` is not allowed
	- exceptions require written justification and follow-up refactor task
- Breaking changes to stored data or calculations require a migration strategy and backwards compatibility plan.
- Security-sensitive changes (auth, permissions, payments) require at least one reviewer to focus specifically on security/privacy.
<!-- Example: All PRs/reviews must verify compliance; Complexity must be justified; Use [GUIDANCE_FILE] for runtime development guidance -->

**Version**: 1.0.0 | **Ratified**: 2026-04-23 | **Last Amended**: 2026-04-23
<!-- Example: Version: 2.1.1 | Ratified: 2025-06-13 | Last Amended: 2025-07-16 -->
