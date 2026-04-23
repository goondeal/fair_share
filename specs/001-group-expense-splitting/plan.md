# Implementation Plan: Group Expense Splitting MVP

**Branch**: `001-group-expense-splitting` | **Date**: 2026-04-23 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/001-group-expense-splitting/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/plan-template.md` for the execution workflow.

## Summary

Deliver an MVP that lets users authenticate, create groups, add members (linked or anonymous), track expense items, compute weighted shares, and run an approval workflow for pay requests.

Implementation follows Clean Architecture: domain use-cases and money math are pure Dart; vendor integrations (Firebase Auth, Firestore, Stripe) live behind API + repository interfaces and can be replaced later.

## Technical Context

**Language/Version**: Dart ^3.11.1 (Flutter stable)  
**Primary Dependencies**: Flutter SDK; Firebase (Auth + Firestore); Stripe SDK; state management (selected in research)  
**Storage**: Cloud database (Firebase-first) for group data + events; local caching optional (post-MVP)  
**Testing**: `flutter_test` for unit/widget tests; targeted integration tests for backend integration  
**Target Platform**: Android, iOS, Web, Windows, macOS, Linux
**Project Type**: Cross-platform mobile application (Flutter)  
**Performance Goals**: Smooth UI (60 fps), member totals update within 2 seconds after changes under normal network conditions  
**Constraints**: Enforce role-based data visibility by policy; money math in minor units; maintainable, provider-agnostic data layer; accessible UI; real-time updates  
**Scale/Scope**: MVP scope: auth + groups + expenses + shares + pay requests + basic theming

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Gates derived from [.specify/memory/constitution.md](../../.specify/memory/constitution.md):

- Clean Architecture boundaries enforced (domain pure Dart; dependencies point inward)
- Provider-agnostic data access (API layer + repository interfaces; no Firebase/Stripe in UI/domain)
- Security/privacy (least privilege; server-side authorization; role-based visibility enforced by policy)
- Correct money math (minor units; deterministic rounding; totals reconcile)
- UI/UX requirement met (clean/modern/simple; consistent and accessible; light/dark themes)

Status (pre-design): PASS (plan will preserve these gates)

Status (post-design): PASS (see [research.md](research.md) and [data-model.md](data-model.md))

## Project Structure

### Documentation (this feature)

```text
specs/001-group-expense-splitting/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)
```text
lib/
├── main.dart
└── src/
  ├── app/
  │   ├── fair_share_app.dart
  │   └── routing/
  ├── core/
  │   ├── errors/
  │   ├── money/
  │   ├── logging/
  │   └── config/
  └── features/
      ├── auth/
      │   ├── domain/
      │   ├── data/
      │   └── presentation/
      ├── groups/
      │   ├── domain/
      │   ├── data/
      │   └── presentation/
      ├── expenses/
      │   ├── domain/
      │   ├── data/
      │   └── presentation/
      └── payments/
          ├── domain/
          ├── data/
          └── presentation/

test/
├── core/
└── features/

integration_test/
└── smoke_test.dart
```

**Structure Decision**: Feature-first Clean Architecture under `lib/src/features/*` to keep boundaries explicit and make provider swaps (Firestore/Stripe) local to `data/`.
