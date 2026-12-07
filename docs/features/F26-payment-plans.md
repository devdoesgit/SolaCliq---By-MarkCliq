# F26 Payment plan per project

Status: built 2026-12-07 (server, contract, website); the app needed no change.

## Why

Every customer pays differently: one pays 30/60/10, another 50/50, another
a booking amount and then the rest. Today every project gets the same
fixed plan (`default_plan` in `backend/src/routes/install.rs`: 30% advance,
60% on installation, 10% on handover). The owner's request: the admin sets
each customer's plan, and the customer sees the same plan in the app.

## What it does

1. **Set at KYC approval.** The Verify dialog on the website, where the admin
   already enters the total and subsidy, gets a payment plan below them.
   - It starts filled with 30/60/10 of the total, so a usual project is one
     click, as today.
   - Each instalment has a name ("Advance"), an amount in rupees and an
     optional "when" line ("After net meter").
   - There are 1 to 6 instalments. Each is at least ₹1, and together they
     add up to the total exactly. The dialog shows what is left to place.
   - Quick fill buttons for 30/60/10, 50/50 and 100%. The last instalment
     takes what rounding leaves.
2. **Edit later.** A project's page has "Edit payment plan". Paid and
   claimed instalments are locked; the admin changes, adds or removes the
   rest, which still have to add up to the total. Changing the total
   (already possible) asks the admin to fix the plan in the same dialog.
3. **The customer sees it.** The app's Payments tab already lists whatever
   instalments the server sends, so the app needs no change.

## Rules

- The first instalment is the **advance**: commissions wait for it, and the
  Projects list shows its status, as today.
- After the first, each instalment is asked for by hand ("Ask for it"), as
  the handover instalment is today. Tying one to a stage is a later step.
- Money is integer paise; the amounts are whole rupees.
- A paid or claimed instalment never changes, and is never removed.
- Every change is checked on the server in one transaction, locking the
  project's payments (no two admins editing at once leave a wrong sum).

## API

- `POST /orgs/{org_id}/customers/{customer_id}/verify`: optional `plan`
  (list of `{label, detail?, amount}`); left out, the 30/60/10 plan, so
  older website builds keep working.
- `PUT /orgs/{org_id}/admin/customers/{customer_id}/plan`: the whole plan,
  `{total, instalments}`. Errors: `plan.sum` (doesn't add up),
  `plan.locked` (a paid or claimed instalment changed), 1 to 6
  instalments, field errors as `instalments[i].amount`.

## Not in this feature

- A company-wide default plan in Settings (the 30/60/10 fill stays).
- Percentages stored on the plan (amounts are what the customer pays).
- Instalments asked for automatically at a stage.
