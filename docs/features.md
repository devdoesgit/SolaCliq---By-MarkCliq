# Features

Built one at a time. Each feature is small, finished and tested before the
next one starts.

**Build order: mobile first, admin website last** (decided 2026-10-18).
The mobile screens are built and run against the mock; the backend now
catches up phase by phase (`backend-phases.md`). The admin side of every
feature is built last; until then MarkCliq and org admins use the API
directly or the seed.

Admin order: F3 → F4 → F5 → F6 → F7 → F8 → F11 → F12 → F13 → F14 (F2
review page if needed).
The phases that replace it (W0 to W6, approved 2026-11-22): `features/admin-website.md`.

Status: `planned` → `spec` (spec written, under review) → `building` →
`done`.

| # | Feature | Status |
|---|---|---|
| F0 | Foundation | done (CI with the first deploy) |
| F1 | Accounts and login | done (app, website, backend; SMTP with the first deploy); sign-up takeover QA-27 fixed 2026-11-22 (code first) |
| F2 | Company registration and MarkCliq review | done (app form, backend; review through the API, no website page; GST lookup API later) |
| F3 | Team: org admin creates worker and agent accounts | done (app, backend, website Team page 2026-11-22) |
| F4 | Customers and install stages | app registration and KYC review built. Dashboard registration and document replacement added 2026-12-11. [Customer registration](features/F4-customer-registration.md) |
| F5 | Documents | built: up to 5 files per document, 50 MB each (`features/F5-documents.md`); not yet run on a phone or real R2 |
| F6 | Worker jobs and geotagged installation photos | building (admin website built 2026-11-22; worker screens on the mock; spec and endpoints await owner review) |
| F7 | Expenses and the approvals queue | building (admin expenses built 2026-11-22, queue screen is W5; worker: log, sent, list, detail, replace receipt; spec to write) |
| F8 | Agent commission | building (admin website built 2026-11-22; mobile: commission on review, earnings, payout bank; endpoints await owner review) |
| F9 | Customer app: stage, cost breakdown, payments | building (admin payments and UPI id built 2026-11-22; mobile: track, payments with UPI or bank claim, documents; endpoints await owner review) |
| F10 | Customer linking | planned |
| F11 | Referrals | planned |
| F12 | Notifications | built 2026-11-17: in-app lists for every role and Personal, settings, and push (`features/F12-notifications.md`), run end to end on a phone through the real FCM |
| F13 | Distribution and updates | building: download page `/app` with QR built 2026-11-30, APK bucket to set up; updater next (`features/F13-distribution.md`) |
| F14 | Platform admin: suspend, support access | planned |
| F15 | Company logo | building 2026-11-18: backend and app done, checked end to end with RY Enterprises' logo in the R2 dev bucket; website upload page to build (`features/F15-company-logo.md`) |
| F16 | Agreeing to the terms | built 2026-11-20: backend, app, website pages; checked on the emulator (`features/F16-terms-consent.md`) |
| F17 | Attendance | built: backend and app done 2026-11-22 (offline tap checked on the emulator against the real API); website pages built 2026-11-22 (W6) (`features/F17-attendance.md`) |
| F18 | Account deletion, KYC retention, notices | built 2026-11-22; retention off until switched on; defaults to confirm (`features/F18-data-rights.md`) |
| F19 | Stage templates per company | built 2026-11-23: backend, website editor, New task fills from it, app shows the company's names. 2026-12-07: 1 to 20 stages per company, each project keeps its own copy; backend and website built and tested, not yet released (`features/F19-stage-templates.md`) |
| F20 | Landing-page leads | built 2026-11-23: lead intake, assignment and follow-up. Dashboard conversion from won leads added 2026-12-11. [Leads](features/F20-leads.md) |
| F21 | Editing a team member | built 2026-11-23: role and pay type, resend invite; people keep editing their own details (`features/F21-team-edit.md`) |
| F22 | MarkCliq's company review (website) | built 2026-11-25: Companies list by status, a company's page, approve, reject with a reason, suspend, restore (`features/F22-platform-companies.md`) |
| F23 | Client demo APK | built 2026-11-27: separate demo identity, offline local fixtures and illustrative personas/scenarios (`features/F23-client-demo.md`) |
| F24 | Geotagged proof photos | built 2026-11-29, checked on the emulator: a text stamp like GPS Map Camera's (address from the phone's geocoder, lat and long, time, company) and EXIF GPS on proof photos, made on the phone (`features/F24-geotag-stamp.md`) |
| F25 | Company quotations | built 2026-12-03, reviewed 2026-12-07: quotes for a lead or anyone, revisions, saved packages, a branded PDF made at issue; website only (`features/F25-quotations.md`) |
| F26 | Payment plan per project | built 2026-12-07: the admin sets each project's instalments at Verify and edits them later; paid and claimed ones stay (`features/F26-payment-plans.md`) |

## Which part each feature touches

| # | Backend | Mobile | Admin website |
|---|---|---|---|
| F0 | Axum skeleton, DB, CI | Flutter shell, theme, tooling | React shell, theme |
| F1 | Accounts, auth, tokens and cookies | Sign up, log in | Log in, password reset |
| F2 | Registration, GSTIN check, review | Registration form | (later) review page |
| F3 | Memberships | Org switcher | Team accounts |
| F4 | Customers, stages, costs, payments | Agent: my customers | Customers, pipeline, detail |
| F5 | Uploads, documents | — (to confirm) | Documents on customer detail |
| F6 | Jobs, captures | Worker jobs, camera capture | Assign jobs, review photos |
| F7 | Expenses, approvals | Log expenses | Approvals queue |
| F8 | Commission | Enter commission | Approve commission |
| F9 | Customer read endpoints | Customer: stage, costs, payments | — |
| F10 | Linking on verified email/phone | Link notice | — |
| F11 | Referral codes, attribution | Share link | Referral settings |
| F12 | Email, push, in-app | Notifications | Notifications |
| F13 | — | Updater, Shorebird, signing | APK download page |
| F14 | Suspension, support access, audit | Suspended-org message | Org list, suspend, support access |
| F15 | Logo upload kind, set and remove, link in `/me` | Logo in the home header and workspace list | Logo upload in settings |
| F16 | Agreements table, `terms_version`, `/me/terms` | Tick on sign-up and registration, "Before you start" screen | Public terms and privacy pages |
| F17 | Attendance days, start and end of day | "Start day" and "End day" on Home | Today and month views, CSV |
| F19 | `org_stages`, `customer_stages`, `/stages`, names everywhere | The project's own stage names and count | Stages in Settings (1 to 20); New task fills from the project's copy |
| F20 | `leads`, lead key, `POST /leads` | "Leads for you" on Customers, lead page | Leads, lead page, key in Settings |
| F21 | `PATCH` member, resend invite | New role's home on next load | Role and pay on the member page, Resend invite |
| F24 | — | Stamp and EXIF on proof photos (address from the phone) | — (photos show the stamp) |
| F25 | `quotations`, revisions, packages, PDF at issue | — | Quotes, a quote's page, Quotes on a lead |

## Scope per feature

**F0 Foundation.** Repo layout, Flutter and React app shells with the MarkCliq
theme, OpenAPI spec skeleton, client generation, Prism mock, dev tooling
(emulator, MCP servers), CI.

**F1 Accounts and login.** Global user accounts, email signup and
verification, login, password reset, bearer tokens (mobile) and cookies
(admin), roles from memberships.

**F2 Company registration.** A company registers in the app with its GST
details; the server checks the GSTIN (checksum; PAN and state from it)
and saves it pending with its owner as admin. MarkCliq checks it, calls
them, and approves or rejects it (with a reason emailed). Later: GST
verification API to pre-fill the form and catch cancelled GSTINs.

**F3 Team.** Org admin creates worker and agent accounts; an existing email
gets a membership instead of a new account; org switcher.

**F4 Customers.** Customer records, install stages, stage changes, cost
breakdown and recorded payments (admin side). Agents register customers in
the app: the account is created and the email verified with a code the
customer reads out; registration status draft → submitted → verified /
rejected, decided by the org admin.

**F5 Documents.** Upload and view customer documents through presigned R2
URLs; document types; role-based access.

**F6 Worker jobs.** Assign workers to customers; worker sees their jobs;
live-camera capture with GPS, accuracy and time; the server
stores them as sent.

**F7 Expenses.** Workers and agents log expenses with receipts; the shared
approvals queue for the org admin. Spec: `features/F7-expenses.md`.

**F8 Commission.** Agents enter commission per customer; goes through the
approvals queue.

**F9 Customer app.** Customer sees stage timeline, cost breakdown and
payments. Spec: `features/F9-customer-install.md`.

**F10 Customer linking.** Auto-link org customer records to accounts on
verified email or phone; notify on every link.

**F11 Referrals.** Referral links for agents and customers; attribution;
bonus or discount set by the org admin.

**F12 Notifications.** In-app for everyone; email for customers; SMS once
DLT registration is done.

**F13 Distribution.** Download page, APK on R2, `latest.json` updater,
Shorebird patches, signing setup.

**F14 Platform admin.** Suspend orgs; time-limited, logged support access.

**F16 Agreeing to the terms.** Every account ticks to agree to the Terms of
Use and Privacy Policy (`legal/`); the server records who, which version,
when and where from.

**F17 Attendance.** Every EPC Installer and Sales Agent marks their own
day in the app: "Start day" and "End day", timed by the server's clock.
No location, no photo. Offline taps are sent later with the phone's
time and flagged if it is far from when they arrived; a day never ended
shows "no check-out". The org admin only monitors: today (who's in,
since when, who hasn't started) and a month grid with a CSV export, on
the website. The admin doesn't mark or correct anyone. Out of scope:
location, selfies, leave, holidays, payroll.

**F23 Client demo APK.** A separate `[DEMO] SolaCliq` Android app identity
for client walkthroughs. Every API-shaped response is served locally from
OpenAPI examples; requests, uploads and submissions never reach a backend or
storage service. Persona and workspace switching, quick forms and local
scenario controls exercise built mobile flows with clearly illustrative
data. Writes only simulate success in memory and reset on process restart.
No API endpoints are added.

## Per-feature spec

`docs/features/F<n>-<name>.md`, written when a feature starts: goal,
users, in and out of scope, API, screens, data, acceptance checks, notes.
