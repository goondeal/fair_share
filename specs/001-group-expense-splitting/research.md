# Research & Decisions: Group Expense Splitting MVP

**Date**: 2026-04-23  
**Branch**: `001-group-expense-splitting`

This document resolves planning unknowns and records decisions with rationale and alternatives.

## Decision 1: State management approach

- **Decision**: Use a single, test-friendly state management solution across the app (e.g., Riverpod or BLoC), and keep state logic in `presentation/` only.
- **Rationale**: Consistency reduces maintenance; testing is easier when state is isolated from vendor SDKs.
- **Alternatives considered**:
  - `setState` everywhere (simple, but scales poorly)
  - Multiple patterns per feature (inconsistent; harder onboarding)

## Decision 2: Money representation and rounding

- **Decision**: Represent money in minor units as integers (e.g., cents). Use deterministic rounding that always reconciles totals.
- **Rationale**: Avoid floating-point errors; ensure auditability.
- **Rounding rule**:
  - Compute each member’s raw share as `item_total_minor * weight / sum(weights)`.
  - Assign floor shares first.
  - Distribute remaining cents by largest fractional remainder (stable tie-breaker by member id) until `sum(shares) == item_total_minor`.
- **Alternatives considered**:
  - Bankers rounding per member (can fail reconciliation)
  - Floating point with rounding at the end (platform-dependent drift)

## Decision 3: Currency model

- **Decision**: Currency is per-group (single currency code for all items in the group).
- **Rationale**: Keeps calculations and display consistent.
- **Default**: Use the creator’s locale currency at group creation.
- **Alternatives considered**:
  - Multi-currency items (high complexity for MVP)

## Decision 4: Role-based visibility enforcement

- **Decision**: Enforce member vs admin visibility at the data-access policy level, not only in UI.
- **Rationale**: Matches constitution; prevents accidental data leaks.
- **Approach (Firebase-first)**:
  - Store group-wide inputs (items, members, weights) in admin-readable collections.
  - Store per-user derived outputs (member shares + totals) in user-scoped documents readable by that user.
  - Recompute derived outputs whenever items/weights change.
- **Alternatives considered**:
  - Let all members read items/weights and rely on UI to hide breakdowns (violates constitution’s policy requirement)

## Decision 5: Real-time updates model

- **Decision**: Consumers subscribe to real-time streams of the data they are authorized to see.
- **Rationale**: Keeps group totals “live” for admins and members.
- **Alternatives considered**:
  - Polling (higher latency; more bandwidth)

## Decision 6: Member addition modes and invitations

- **Decision**: Admin can add members in two modes:
  - **Direct add**: member is linked immediately (if account exists) or becomes “pending link”.
  - **Invite**: an invitation is created and must be accepted by the target user.
- **Rationale**: Matches requirement for configurable behavior; supports onboarding.
- **Default**: Direct add (can be changed in user settings).

## Decision 7: Anonymous member linkage

- **Decision**: Anonymous members are allowed. Linking an anonymous member to a registered user is a controlled admin action.
- **Rationale**: Keeps early onboarding simple while preventing accidental reassignment.

## Decision 8: Stripe usage scope (tips)

- **Decision**: Stripe is used for optional “tips” only (support/app tip), not for settling group balances in MVP.
- **Rationale**: Limits scope; keeps settlement workflow independent of payment rails.
- **Alternatives considered**:
  - Full peer-to-peer settlement (higher compliance + product complexity)
