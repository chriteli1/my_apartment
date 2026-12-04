# Building Management Platform

A web application for professional building-management offices in Greece. It is
intended to help offices manage apartment buildings, organize shared expenses,
track payments, and communicate with residents from one place.

The project is being built in stages. The current version provides office staff
accounts and basic building management; resident and financial workflows are
planned, not yet available.

## Who it is for

- **Building-management offices** are the primary customers. Each office has its
  own workspace and manages its own buildings.
- **Office staff** sign in through an office membership. Administrators and
  managers can add and edit buildings; accountants can view them.
- **Residents and property owners** are planned users. They do not yet have
  resident accounts or apartment access in the application.

A staff member may belong to more than one office and select which office to
work in after signing in.

## Current user flow

1. An office staff member signs in with their email and password.
2. If they belong to multiple offices, they choose the office to work in.
3. The dashboard shows the selected office and links to its buildings.
4. An office administrator or manager can add a building and edit its name and
   address details. Accountants can view the building list and details.
5. Staff can request a password reset if they cannot sign in.

There is not yet a public signup flow. Development accounts are created locally
for testing; production onboarding and staff invitations are future work.

## Planned capabilities

The MVP roadmap includes:

- Managing apartments, owners, tenants, and access permissions
- Recording shared expenses and allocating them by ownership shares (`χιλιοστά`)
- Tracking payments, balances, and outstanding amounts
- Generating monthly expense statements
- Giving residents access to their statements and building announcements

Online payments, invoice OCR, SMS notifications, and advanced maintenance
management are later possibilities. See the [implementation plan](IMPLEMENTATION_PLAN.md)
for the technical design, milestones, and current checklist.
