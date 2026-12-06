# F25 Company quotations

Status: built 2026-12-03, reviewed and fixed 2026-12-07 (website only;
not in the app). Backend tests (`backend/tests/quotations.rs`, 3) and
website tests (`company quotations` in `admin/src/features/admin.test.tsx`).
Written after the code, at the 2026-12-07 review: the spec-first step was
missed.

## Goal

A company's admin sends a homeowner a proper quotation, with the
company's logo, as a PDF, from the lead it came from or for anyone else,
without Word or Excel. Step 4 ("Design and quote") of the vendor's
journey.

## Who

Company admins, on the website (Quotes in the sidebar, and Quotes on a
lead's page). Agents, installers and customers don't see quotations yet.

## How it works

- **New quote:** from a lead (its name, phone, email and city/PIN are
  copied in, and can be changed) or standalone. The admin enters items
  (description, quantity, unit price), the estimated subsidy, terms, and
  a "Valid until" date.
- **Prices include GST.** Items are entered as the customer pays them;
  the quotation says "Total, GST included". No GST rate or breakdown yet
  (Open, below).
- **References:** `QT-0001`, per company, never reused.
- **Revisions:** a quotation starts as revision 1, a draft. **Issue**
  makes its PDF once and locks it. To change an issued quotation, **Create
  revision** copies it into a new draft (revision 2), and so on. Every
  issued PDF stays downloadable.
- **Valid until:** from today up to a year ahead (India dates), checked
  when saved and again when issued: a draft that has run past its date
  can't be issued until it's given a new one.
- **Packages:** a company's saved items, subsidy and terms ("3 kW home
  kit"), to start a quotation from. A quotation keeps its own copy, so
  changing or removing a package changes no quotation.
- **Two admins at once:** each edit names the version it started from;
  the second to save is told the quotation changed (409).
- **Delete:** an admin can delete a quotation, all its revisions and
  PDFs, after confirming. Deleting a lead deletes its quotations too.

## The PDF

A4, made on the server when a revision is issued, stored with it, and
never re-made (`backend/src/routes/quotations/pdf.rs`, `render.py`):

- the company's logo, name, address, GSTIN and phone, **as they were at
  issue**
- "Solar quotation", reference, revision, issue date, valid until
- who it's for: name, phone, email, location
- the items as a table (Item, Quantity × unit price, Amount; the headings
  repeat on each page)
- Total (GST included), estimated subsidy, estimated cost after subsidy,
  and a line saying the subsidy is paid later into the customer's
  account
- terms; page numbers and the reference in the footer
- any Indian script (Noto fonts), amounts in Indian grouping
  (₹1,95,000.00), dates as "7 Dec 2026"

## API

All `admin` scope, company admins only:

| Endpoint | Use |
|---|---|
| `GET /orgs/{org_id}/admin/quotations?lead_id&cursor&limit` | List, newest first |
| `POST /orgs/{org_id}/admin/quotations` | Create (*idem*: `Idempotency-Key`) |
| `GET`, `PUT`, `DELETE /orgs/{org_id}/admin/quotations/{quote_id}` | Read; save a draft (`revision`, `version`); delete |
| `POST .../{quote_id}/issue` | Issue a draft (`revision`, `version`); repeating it is harmless |
| `POST .../{quote_id}/revise` | Copy an issued revision into a new draft |
| `GET .../{quote_id}/revisions/{revision}/pdf` | The issued PDF |
| `GET /orgs/{org_id}/admin/quotation-packages` | Saved packages |
| `PUT`, `DELETE .../quotation-packages/{package_id}` | Save (`version` 0 = new); remove |

Errors: `quotation.changed` (409); field errors (422) for items (1 to 60,
quantity 1 to 100,000), prices, subsidy (up to the total), text lengths
and `valid_until`; 503 when the PDF can't be made right now (the logo
couldn't be read, three already being made, or it took over 12 seconds):
the draft stays a draft and can be issued again.

## Data

`quotations`, `quotation_revisions` (the draft as JSON, the total, and
once issued the PDF) and `quotation_packages`, all company-scoped by
row-level security (migration `20261203000001_company_quotations.sql`).
Data policy: `docs/data-policy.md`, "Company quotations".

## Decisions

In `docs/decisions.md`, 2026-12-07: the PDF is made by Python in the
API's image, and issued PDFs are stored in Postgres.

## Open

- **GST:** show the rate and amount (solar systems are often billed
  partly as goods and partly as services, at different rates)? Ask the
  pilot vendor and their accountant.
- Quotes from the app, for agents on site.
- Sending the PDF by WhatsApp or email from SolaCliq.
- A quotation turning into a customer's agreed price when they sign up.

## Not in this feature

E-signatures, payment links, the government portal.
