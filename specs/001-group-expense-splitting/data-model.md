# Data Model: Group Expense Splitting MVP

**Date**: 2026-04-23  
**Spec**: [spec.md](spec.md)

This document defines the domain entities, key fields, relationships, and state transitions needed for the MVP.

## Domain Entities

### User

- **Fields**: `id`, `displayName`, `email?`, `phone?`, `createdAtUtc`, `settings`
- **Settings**:
  - `memberAddMode`: `direct` | `invite`

### Group

- **Fields**: `id`, `name`, `currencyCode`, `createdByUserId`, `createdAtUtc`
- **Relationships**:
  - has many `GroupMember`
  - has many `ExpenseItem`
  - has many `PayRequest`

### GroupMember

Represents a participant in a group.

- **Fields**: `id`, `groupId`, `role`, `weight`, `displayName`, `linkedUserId?`, `createdAtUtc`
- **Role**: `superAdmin` | `admin` | `member`
- **Invariants**:
  - `weight` is a non-negative integer
  - `linkedUserId` is optional (anonymous members have no linked user)

### ExpenseItem

- **Fields**: `id`, `groupId`, `title`, `amountMinor`, `createdByMemberId`, `createdAtUtc`, `updatedAtUtc?`, `isDeleted`
- **Invariants**:
  - `amountMinor` is an integer >= 0

### MemberShare (derived)

Represents a member’s share for a specific expense item.

- **Fields**: `groupId`, `memberId`, `itemId`, `amountMinor`
- **Invariants**:
  - Sum of `MemberShare.amountMinor` over all members for an item equals `ExpenseItem.amountMinor`

### MemberTotals (derived)

- **Fields**: `groupId`, `memberId`, `totalOwedMinor`, `totalPaidMinor`, `amountLeftMinor`
- **Invariants**:
  - `amountLeftMinor = totalOwedMinor - totalPaidMinor`
  - All totals are integers in minor units

### PayRequest

- **Fields**: `id`, `groupId`, `requestedByMemberId`, `amountMinor`, `note?`, `status`, `createdAtUtc`, `reviewedByMemberId?`, `reviewedAtUtc?`
- **Status**: `pending` | `approved` | `rejected`

### Invitation

- **Fields**: `id`, `groupId`, `createdByMemberId`, `targetEmailOrPhone`, `status`, `createdAtUtc`, `resolvedAtUtc?`, `resolvedByUserId?`
- **Status**: `pending` | `accepted` | `declined` | `expired`

## State Transitions

### PayRequest

- `pending` → `approved` (admin action)
- `pending` → `rejected` (admin action)

Effects:
- On approval, `MemberTotals.totalPaidMinor` increases by `amountMinor` for the requester, and `amountLeftMinor` updates.

### ExpenseItem

- `create/update/delete` triggers recomputation of `MemberShare` and `MemberTotals`.

## Validation Rules

- Member weights: positive integer (default 1).
- Item amounts: integer minor units; reject negative values.
- Pay request amount: integer minor units; must be > 0 and <= member’s current `amountLeftMinor` (unless explicitly allowed by future business rule).
