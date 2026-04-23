# Feature Specification: Group Expense Splitting MVP

**Feature Branch**: `001-group-expense-splitting`  
**Created**: 2026-04-23  
**Status**: Draft  
**Input**: User description: "Fair Share: create groups, add members with weights, add expense items with prices, automatically calculate what each member owes; members see their own shares and totals; members submit pay requests that admins approve; support email/password, phone, and Google sign-in; include optional tipping via payment gateway."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Account access & group list (Priority: P1)

As a user, I can create an account or sign in, then see all groups where I’m a member.

**Why this priority**: Without account access and group list, no other journey is reachable.

**Independent Test**: A tester can create/sign in to an account and verify the initial screen lists the user’s groups (or an empty state if none).

**Acceptance Scenarios**:

1. **Given** I am not signed in, **When** I complete sign up with an allowed method, **Then** I am signed in and taken to my groups list.
2. **Given** I am signed in and belong to groups, **When** I open the app, **Then** I see a list of those groups.
3. **Given** I am signed in and belong to no groups, **When** I open the app, **Then** I see an empty state with a clear action to create a group.

---

### User Story 2 - Create a group and add members (Priority: P1)

As a user, I can create a new group and add members to it, so we can start tracking shared expenses.

**Why this priority**: A group is the core container for members and expenses.

**Independent Test**: A tester can create a group, add at least one member (by contact or by name), and see the member list updated.

**Acceptance Scenarios**:

1. **Given** I am signed in, **When** I create a group with a name, **Then** the group is created and I become the super admin.
2. **Given** I am a super admin, **When** I promote a member to admin, **Then** that member gains admin permissions.
3. **Given** I am an admin, **When** I add a member by email or phone, **Then** that group appears in the member’s group list once the account is recognized/linked.
4. **Given** I am an admin, **When** I add a member anonymously by name only, **Then** the member appears in the group as an anonymous participant.

---

### User Story 3 - Add expenses and compute weighted shares (Priority: P1)

As an admin, I can add, update, and delete expense items with prices and member weights, and the app automatically calculates each member’s share.

**Why this priority**: Automatic share calculation is the primary value of the product.

**Independent Test**: A tester can create a group, add an item, adjust weights, and verify each member’s owed amount updates and remains consistent.

**Acceptance Scenarios**:

1. **Given** a group with members, **When** an admin adds an item with a price, **Then** shares are calculated for all members using default weight = 1.
2. **Given** an item exists, **When** an admin changes a member’s weight, **Then** the shares are recalculated and totals remain consistent.
3. **Given** multiple items exist, **When** an admin deletes one item, **Then** member totals update to reflect the change.

---

### User Story 4 - Member view: my shares and totals (Priority: P2)

As a member, I can see only my own shares and my totals (total owed, total paid, amount left) for a group.

**Why this priority**: Members need clarity on what they personally owe, without exposing other members’ details.

**Independent Test**: A tester can sign in as a non-admin member and confirm they can see their own breakdown and totals but not other members’ shares.

**Acceptance Scenarios**:

1. **Given** I am a non-admin member of a group, **When** I view the group, **Then** I see my shares and totals only.
2. **Given** I am a non-admin member, **When** I attempt to view another member’s share breakdown, **Then** access is denied or the information is not shown.

---

### User Story 5 - Pay requests with admin approval (Priority: P2)

As a member, I can submit a pay request for an amount I claim I paid, and an admin must approve it before it affects balances and any optional payment flow is executed.

**Why this priority**: This supports accountable settlement workflows and avoids unilateral balance changes.

**Independent Test**: A tester can submit a pay request as a member, then approve/reject it as an admin, verifying totals update only after approval.

**Acceptance Scenarios**:

1. **Given** I am a member with an outstanding balance, **When** I submit a pay request, **Then** it is created with a pending status.
2. **Given** a pay request is pending, **When** an admin approves it, **Then** group/member totals update accordingly and the request becomes approved.
3. **Given** a pay request is pending, **When** an admin rejects it, **Then** totals do not change and the request becomes rejected.

### Edge Cases

- What happens when an expense price is zero or extremely large?
- What happens when a member weight is missing, zero, or negative?
- How are rounding differences handled so totals always reconcile?
- What happens when an anonymous member later registers and should be linked to an existing participant?
- What happens when a member is removed from a group that already has expenses?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST allow users to create an account and sign in using email/password, phone number, or Google.
- **FR-002**: System MUST show the signed-in user a list of groups they are a member of, including an empty state when none exist.
- **FR-003**: Users MUST be able to create a group.
- **FR-004**: The group creator MUST become the super admin by default.
- **FR-005**: Super admins MUST be able to grant and revoke admin role to/from group members.
- **FR-006**: Admins MUST be able to add members to a group either:
  - by email or phone (linked membership), or
  - anonymously by name only.
- **FR-007**: System MUST support a user setting that controls whether adding a member by email/phone adds directly or sends an invitation.
- **FR-008**: Admins MUST be able to add, update, and delete expense items with prices.
- **FR-009**: System MUST support per-member weights for share calculation, with a default weight of 1.
- **FR-010**: System MUST automatically calculate each member’s owed share whenever items or weights change.
- **FR-011**: Members MUST be able to view their own shares and totals for a group.
- **FR-012**: Non-admin members MUST NOT be able to view other members’ share details.
- **FR-013**: Members MUST be able to create a pay request with an amount and optional note.
- **FR-014**: Admins MUST be able to approve or reject pay requests.
- **FR-015**: System MUST update balances/totals only after a pay request is approved.
- **FR-016**: System MUST provide a clean, modern, simple-to-use UI that is consistent across platforms and accessible.
- **FR-017**: System MUST support multiple themes including light and dark modes.
- **FR-018**: UI MUST be responsive across common screen sizes.
- **FR-019**: System SHOULD support an optional tipping payment via a payment gateway.

### Key Entities *(include if feature involves data)*

- **User**: Account identity; authentication methods; preferences (e.g., invitation behavior).
- **Group**: Container for shared expenses; name; creator; roles/permissions; membership list.
- **GroupMember**: A user-linked or anonymous participant; role (member/admin/super admin); weight.
- **ExpenseItem**: A named cost with a price and metadata (created by, timestamps).
- **MemberShare**: Derived amount owed per member, per item and/or aggregated.
- **MemberTotals**: Aggregated totals per member (total owed, total paid, amount left).
- **PayRequest**: Member-submitted request; amount; status (pending/approved/rejected); audit fields.
- **Invitation**: Optional flow to add a member by contact with acceptance tracking.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A new user can sign up/sign in and reach the groups list in under 2 minutes.
- **SC-002**: A super admin can create a group and add at least 2 members in under 2 minutes.
- **SC-003**: After adding/updating/deleting an item, the app displays updated member totals within 2 seconds under normal network conditions.
- **SC-004**: For test scenarios covering weights and rounding, the system always reconciles totals (no unexplained remainder).
- **SC-005**: In usability testing, at least 90% of participants can complete “add item → view my share” on first attempt without assistance.

## Assumptions

- Users may have intermittent connectivity; the app surfaces clear loading and error states.
- Monetary currency is configured per group; all amounts in a group use the same currency.
- Weights are positive integers by default; missing weights are treated as 1.
- Anonymous members are supported for early usage and may be linked to a user account later.
- Approval workflow is required for pay requests before balances change.
