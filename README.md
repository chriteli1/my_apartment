# Building Management Platform

A web application for professional building-management offices in Greece. It is
intended to help offices manage apartment buildings, organize shared expenses,
track payments, and communicate with residents from one place.

The project is being built in stages. The current version provides office staff
accounts, building and apartment management, office-issued resident invitations,
and resident access to assigned apartment details. Financial workflows are still
planned.

## Who it is for

- **Building-management offices** are the primary customers. Each office has its
  own workspace and manages its own buildings.
- **Office staff** sign in through an office membership. Administrators and
  managers can add and edit buildings; accountants can view them.
- **Residents** receive accounts through the office managing their apartment.
  After setting a password from the invitation, they can sign in and view only
  apartments assigned to their account.

A staff member may belong to more than one office and select which office to
work in after signing in.

## Current user flow

1. An office staff member signs in with their email and password.
2. If they belong to multiple offices, they choose the office to work in.
3. The dashboard shows the selected office and links to its buildings.
4. An office administrator or manager can add buildings and apartments.
   Assigning a new resident email to an apartment creates an account and sends
   an invitation to set its password. Accountants can view buildings.
5. Residents can sign in and view their assigned apartments.
6. Staff and residents can request a password reset if they cannot sign in.

There is no public signup flow. Resident accounts are created through the
managing office; office staff onboarding is managed separately.

## Planned capabilities

The MVP roadmap includes:

- Managing apartments, residents, and access permissions
- Recording shared expenses and allocating them by ownership shares (`χιλιοστά`)
- Tracking payments, balances, and outstanding amounts
- Generating monthly expense statements
- Giving residents access to their statements and building announcements

Online payments, invoice OCR, SMS notifications, and advanced maintenance
management are later possibilities. See the [implementation plan](IMPLEMENTATION_PLAN.md)
for the technical design, milestones, and current checklist.
