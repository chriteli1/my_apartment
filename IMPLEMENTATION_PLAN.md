# SaaS Building Management Platform - Implementation Plan

## Status

- [x] RSpec test framework configured
- [x] PostgreSQL configured for development and test
- [ ] Customer discovery and MVP scope validated
- [x] Multi-tenant foundation
- [x] Authentication and authorization
- [ ] Building, apartment, and resident management
- [ ] Expense allocation and balance tracking
- [ ] PDF statements
- [ ] Resident portal and announcements
- [ ] Pilot deployment and feedback

## Product Goal

Build a multi-tenant Rails SaaS for Greek professional building-management offices.
The MVP must reduce administrative work by centralizing building data, calculating
shared-expense allocations using ownership percentages (`χιλιοστά`), generating
statements, and giving residents access to building financial information.

## Existing Technical Baseline

- Rails 8.1
- PostgreSQL
- Hotwire/Turbo/Stimulus
- Propshaft asset pipeline
- Import maps
- Active Record
- bcrypt password authentication
- Solid Cache, Queue, and Cable
- RSpec, Capybara, and Selenium WebDriver
- Kamal deployment configuration

The application currently has `users`, `offices`, `office_memberships`,
`buildings`, and `apartments` tables. Each apartment has one required resident
account reference. Staff authentication uses Rails sessions and
`has_secure_password`; office context is selected from the user's office
memberships. Password reset uses expiring signed tokens and invalidates existing
sessions after a password change.

## Architecture

### Tenant Model

Use an office as the tenant boundary. Every building belongs to one office and
all tenant-owned records must be reachable only through that office.

Recommended isolation approach:

- Every tenant-owned table has `office_id`
- Controllers load records through `Current.office`
- Queries use `office_id` on the office association or a tenant-scoping concern
- Tests explicitly attempt cross-office access and require a denied/not-found result
- Database foreign keys enforce tenant record ownership where practical

For the MVP, avoid row-level PostgreSQL policies and use Rails scoping consistently.
This may be revisited before a larger release.

### Authentication

Implement Rails session authentication using `has_secure_password`.

Current implementation provides staff email/password sign-in, sign-out, session
rotation on sign-in, office selection for users with multiple memberships, and
password reset with expiring signed tokens. Office staff create resident
accounts by assigning an email address to an apartment. New residents receive
an invitation to set their password. Residents can then sign in and access only
their assigned apartments; apartment relationships do not grant office staff
roles.

Development email uses MailCatcher at SMTP `127.0.0.1:1025` with its web UI at
`http://127.0.0.1:1080`. Production email delivery remains to be configured.

Planned additions:

- Email confirmation
- Production password-reset email delivery configuration

## Domain Plan

### Tenant and Identity

```text
Office
  has_many OfficeMembership
  has_many User

User
  has_many OfficeMembership

OfficeMembership
  belongs_to Office
  belongs_to User
  enum role: office_admin, manager, accountant
```

`OfficeMembership` is for office staff only. Residents receive access through
their apartment relationships, not an office staff membership.

#### Initial tables

- `offices`
  - `name`
  - `tax_number` or Greek VAT identifier
  - `address`
  - `phone`
  - `email`
  - timestamps
- `users`
  - existing migration plus `first_name`, `last_name`, `confirmed_at`
- `office_memberships`
  - `office_id`
  - `user_id`
  - `role`
  - timestamps
  - unique index on `[office_id, user_id]`

### Buildings

```text
Building
  belongs_to Office
  has_many Apartment
  has_many AllocationScheme
  has_many Announcement
```

Fields:

- `office_id`
- `name`
- `address`
- `postal_code`
- `city`
- optional tax identifier
- timestamps

Indexes:

- `[office_id, id]`
- `[office_id, name]`

### Apartments

```text
Apartment
  belongs_to Building
  belongs_to User, as resident
  resident is responsible for apartment charges
```

Fields:

- `building_id`
- required `resident_id` referencing `users`
- `unit_number`
- `floor`
- optional description
- timestamps

Add indexes on `[building_id, unit_number]` and a unique unit number within its building.

### Resident Accounts

Every apartment has one required resident account. A `User` may be assigned to
multiple apartments, and may also be an office employee through one or more
`OfficeMembership` records. These relationships are independent: office roles
grant staff permissions, while apartment assignments grant access only to the
assigned apartment data. Resident users do not need an office membership.

The resident is responsible for the apartment's full allocated charges. Owner
records and an owner fallback are not modeled. Apartment expenses are not split
among multiple residents, and resident-assignment history is out of scope for
now.

### Apartment Expense Allocation

Shared expenses are charged to apartments, not directly divided among owners or
residents. The building's allocation scheme determines each apartment's portion
of each cost; the apartment's resident is responsible for that full amount.

Use configurable allocation schemes per building, for example `general`,
`elevator`, or `heating`:

```text
Building
  has_many AllocationScheme

AllocationScheme
  belongs_to Building
  has_many ApartmentAllocationShare
  has_many Apartment, through: ApartmentAllocationShare

ApartmentAllocationShare
  belongs_to AllocationScheme
  belongs_to Apartment
  allocation_thousandths: integer
```

Each expense selects the scheme that applies to it. Four equal apartments could
each have 250 shares in a general scheme. An elevator scheme could assign
different shares by floor or participation, and a heating scheme can use its own
distribution values.

Scheme requirements:

- Shares are configured per apartment and per scheme
- Values are integer thousandths from 0 to 1000; zero explicitly means an
  apartment does not participate in that scheme
- Every apartment in the building has an explicit share for a scheme before
  that scheme is used
- The scheme is complete only when its apartment shares total exactly 1000
- Expenses cannot be allocated through an incomplete scheme
- Changes to a scheme after expenses have been posted require an explicit,
  auditable recalculation; historical charges must not silently change

### Expenses

```text
Expense
  belongs_to Office
  belongs_to Building
  belongs_to AllocationScheme
  has_many ExpenseAllocation
  has_many ActiveStorage::Attachment

ExpenseAllocation
  belongs_to Expense
  belongs_to Apartment
```

Fields:

- `office_id`
- `building_id`
- `category`
- `description`
- `amount_cents`
- `currency`, default `EUR`
- `expense_date`
- `due_date`
- optional period start and period end
- status
- timestamps

Use Active Storage for invoices and supporting documents.
Store monetary values as integer cents, never floating-point values.

Expense allocation rules:

1. Verify the selected scheme belongs to the expense's building and is complete.
2. Load each apartment's allocation share from that scheme.
3. Calculate `floor(amount_cents * allocation_thousandths / 1000)` for each
   apartment.
4. Allocate remaining cents in a documented, deterministic order.
5. Validate allocations sum to the original expense amount.
6. Save expense and allocations atomically in a transaction.
7. Recalculate allocations if the expense amount or allocation scheme changes,
   only with an explicit office action and audit record.

### Payments and Balances

```text
Payment
  belongs_to Office
  belongs_to Apartment
  belongs_to Building

ApartmentBalance
  calculated or materialized by ledger
```

For the MVP, use a ledger-based payment model rather than storing mutable balances.

Payment fields:

- `office_id`
- `apartment_id`
- `amount_cents`
- `paid_at`
- `payment_method`
- `reference`
- optional note
- timestamps

Balance calculation:

```text
allocated charges - recorded payments
```

Use transactions and database constraints to prevent negative or duplicate payments.
No online payment provider is included in the MVP.

### Statements

Generate PDF statements for:

- office
- building
- apartment
- statement period

Each statement includes:

- opening balance
- expense allocations for the period
- payments
- closing balance
- office and building details
- supporting expense references

Implementation:

- Add a PDF gem only after the first vertical slice is working
- Generate statements asynchronously for batch operations
- Store generated PDFs with Active Storage
- Record generation time and period
- Add tests for calculations and PDF content

### Announcements

```text
Announcement
  belongs_to Office
  belongs_to Building
```

Fields:

- title
- body
- published_at
- timestamps

List announcements for residents only for their building.
Publishing and editing must be restricted to office roles.

## Authorization

Implement role checks in a small, centralized policy layer.

Initial role matrix:

| Capability | Office admin | Manager | Accountant | Resident |
|---|---:|---:|---:|---:|
| Office and role management | yes | no | no | no |
| Building management | yes | yes | no | no |
| Expense management | yes | yes | yes | no |
| Payment management | yes | yes | yes | no |
| View own building statement | yes | yes | yes | yes |
| Publish announcements | yes | yes | no | no |

Resident access must also verify apartment or building membership.
Do not rely only on route parameters.

## Routes

Use nested, tenant-visible resources with explicit root and resident routes.

```ruby
namespace :office do
  resources :buildings do
    resources :apartments
    resources :expenses
    resources :payments
    resources :announcements
  end
end

namespace :resident do
  resources :statements, only: [:index, :show]
  resources :announcements, only: [:index, :show]
end
```

Controllers must resolve buildings and nested resources through `Current.office`.

## UI

- Use server-rendered Rails views with Turbo
- Use Stimulus for small interactive behaviors
- Use responsive layouts and accessible form controls
- Build reusable components with partials
- MVP pages:
  - office dashboard
  - buildings list and building detail
  - apartment list and apartment detail
  - expense form and expense detail
  - payment form and apartment balance
  - statement download
  - resident announcement list

## Database and Migration Policy

- Use reversible migrations
- Add foreign keys
- Add unique constraints where ownership rules require them
- Add indexes for tenant and building scopes
- Avoid nullable foreign keys for tenant-owned records
- Recalculate derived data in transactions
- Use migrations for schema changes, not direct database edits

## Testing

Add focused tests in the RSpec structure:

### Model specs

- ownership percentages sum to 1000
- expense allocation precision
- one expense across one, many, and unequal owners
- remainder allocation
- payment and balance calculations
- duplicate and invalid payment prevention
- role membership validation

### Request specs

- office isolation
- unauthorized role access
- nested resource tenant scoping
- resident access to own and other apartments
- expense and payment mutations
- announcement visibility

### System specs

- office creates a building and apartments
- office records an expense
- resident opens a statement
- resident cannot view a neighboring apartment

### Commands

```sh
bin/rails db:prepare
bundle exec rspec
bin/rubocop
bin/brakeman
bin/bundler-audit
```

Use PostgreSQL for test execution. Do not rely on the SQLite file in `storage/`
for application behavior.

## Delivery Milestones

### M1 - Foundation

- [x] Configure development and test PostgreSQL connections
- [x] Add office, membership, and role models
- [x] Require unique, case-insensitive user emails
- [x] Implement staff sign-in and sign-out
- [x] Implement password reset and invalidate sessions after reset
- [x] Establish `Current.office` tenant context and office switching
- [x] Add building-management authorization policy
- [x] Add cross-office isolation tests for building reads and updates
- [x] Verify office selection cannot switch to an unrelated office
- [x] Rate-limit sign-in and password-reset requests

**Acceptance:** Authenticated users can access only their office's buildings.
Building creation and changes are restricted to office administrators and
managers. Invalid password-reset requests do not reveal whether an account
exists. Password-reset links expire and a successful reset invalidates prior
sessions.

### M2 - Buildings and Apartments

- [x] Create building migration and model
- [x] Build office-scoped building list, detail, create, and edit screens
- [x] Add building model and request specs, including cross-office access checks
- [x] Create apartment migration and model
- [x] Require a resident User account for each apartment; remove owner and Person records
- [x] Build apartment management and resident apartment screens
- [x] Add apartment and resident-account model coverage

**Acceptance:** Apartments have unique unit numbers within their building.
Each apartment has exactly one resident account responsible for its full
allocated charges. The system does not divide an apartment's bill among multiple
residents.

### M3 - Expenses

- [ ] Create expense and allocation models
- [ ] Add category and period fields
- [ ] Create building-specific allocation schemes and apartment shares
- [ ] Require each scheme's apartment shares to total 1000 before use
- [ ] Implement deterministic expense allocation by selected scheme
- [ ] Add invoice document uploads
- [ ] Build office expense screens
- [ ] Test rounding and transaction behavior

**Acceptance:** Any valid expense is allocated exactly once, and all allocation
cents sum to the original expense amount.

### M4 - Payments and Statements

- [ ] Create payment ledger
- [ ] Implement apartment balance calculation
- [ ] Create monthly statement query
- [ ] Add PDF generation
- [ ] Add statement download
- [ ] Test opening, charges, payments, and closing balances

**Acceptance:** A PDF accurately represents the apartment balance for the chosen period.

### M5 - Resident Portal

- [x] Add resident account association
- [x] Add office-issued resident invitations and password setup
- [x] Add resident sign-in and apartment-scoped access
- [ ] Add building announcements
- [ ] Display resident statements
- [ ] Show payments and open balances
- [x] Restrict access to resident apartments
- [ ] Add system tests

**Acceptance:** A resident can view only apartments assigned to their account.

### M6 - Pilot Readiness

- [ ] Add pilot seed/import tooling
- [ ] Configure production email delivery and verify password-reset messages
- [ ] Complete responsive UI pass
- [ ] Run full test, security, lint, and audit commands
- [ ] Prepare Kamal environment variables and secrets
- [ ] Create database backup and restore procedure
- [ ] Create office onboarding documentation
- [ ] Pilot with 2-3 offices and 5-10 buildings

**Acceptance:** A pilot office can operate one building and create and deliver a real monthly statement.

## Vertical-Slice Milestone

Before completing later milestones, implement this smallest demonstrable flow:

1. Create an office and administrator.
2. Sign in.
3. Create one building.
4. Add three apartments.
5. Configure apartment allocation shares totaling 1000.
6. Record one shared expense.
7. Generate allocations.
8. Record a payment.
9. Generate an apartment statement.
10. Sign in as a resident and view the statement.

This slice proves staff-issued resident onboarding, authentication, tenant
isolation, apartment allocation, financial rounding, and resident access.

## MVP Exclusions

- Online payment gateway
- Invoice OCR
- Technician and maintenance management
- SMS notifications
- Advanced analytics
- PWA installation
- Independent-manager accounts outside office tenants
- Public resident registration without office approval

## Deferred Architecture Consideration

Do not split the first MVP into separate applications or services. Keep it as a
modular Rails monolith. Introduce background jobs for PDF and notification work
only when needed. Extract services when a tested domain workflow becomes difficult
to maintain inside models and controllers.

## Validation and Business Metrics

- Offices interviewed
- Buildings onboarded
- Statements generated
- Administrative time saved
- Allocation errors reported
- Resident account adoption
- Pilot-to-paid conversion
- Monthly recurring revenue

## Definition of Done

- All relevant checkboxes are completed
- Tenant isolation tests pass
- Financial calculations are tested with integer cents
- The pilot workflow works end to end
- Migrations apply cleanly from a fresh database
- No high-confidence Brakeman findings
- RuboCop and test suite pass
- Deployment configuration and backup procedures are documented
