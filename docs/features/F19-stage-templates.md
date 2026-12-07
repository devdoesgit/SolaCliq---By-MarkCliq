# F19 Stage templates

Each company has its own install stages, 1 to 20 of them (7 until it
changes them), and sets, for each, the checklist and the photos a task
at that stage asks for. Asked by the
owner on 2026-11-23 ("stage templates should be editable for every org");
options chosen the same day.

## Goal

A company's installers see its own words: "Mounting" instead of
"Structure" if that's what they call it, and the checks the company
wants done at each stage, without the admin typing them into every task.

## Rules

- **1 to 20 stages per company (owner, 2026-12-07).** The admin can
  rename, add, remove and reorder them at any time. Before 2026-12-07 it
  was always 7 (owner, 2026-11-23); see "Changed 2026-12-07" below.
- **Defaults.** Until a company changes a stage, it has the standard
  name (Site survey, Structure, Panel installation, Wiring and inverter,
  Earthing, Net meter, Handover) and an empty template.
- **A stage** has a name (1 to 40 characters), a checklist (up to 20
  items, each up to 120 characters) and the photos to take (up to 8
  labels, each up to 60 characters). Blank items are dropped; repeats
  are kept once.
- **Who:** the company's admin edits them on the website (Settings).
  Every member reads them; the app and the website show the company's
  names everywhere a stage is named ("Stage 2 · Mounting").
- **New task** fills its title, checklist and photos from the chosen
  stage's template. The admin can still change them for that task. A
  task keeps what it was created with: editing a template later doesn't
  change tasks already made.
- **Isolation:** templates are company data, under row-level security
  like every company table. Company A never sees company B's.

## Changed 2026-12-07: 1 to 20 stages, and each project keeps its own

Asked by a vendor through the owner on 2026-12-07 ("org1 can have
editable template while org2 might have 7/10 whatever. lets hardfix the
amount at 20"); decided the same day.

### Rules

- **A company's list:** 1 to 20 stages, in order. The admin renames,
  adds (anywhere), removes and reorders them, and saves the whole list
  at once. Every company keeps its current 7 until its admin changes
  them: nothing changes for anyone on release.
- **Each project keeps the stages it started with.** When a customer's
  KYC is approved (the project starts at stage 1), the company's list at
  that moment (names, checklists, photos) is copied to the project. A
  later change to the company's list reaches only projects started after
  it. Owner: "2.a sounds good".
- **"On an older list"** on a project's page means its stages' names or
  order differ from the company's current list; a checklist or photo
  change alone doesn't count (found in review, 2026-12-07).
- **So nothing is blocked.** Removing or reordering a stage that running
  projects are at changes nothing for them: they finish on their copy.
  The Stages page says how many running projects keep the old list.
- **Running projects on release:** every approved customer (anyone
  with a stage), with or without an install, gets a copy of their
  company's current list (today: its 7), so they carry on exactly as now.
- **Everything that counts stages reads the project's copy:** the stage
  a task is for (1 to the project's count), moving to the next stage when
  a task is approved (stopping at its last), handover (its last stage),
  the admin moving a project's stage by hand (1 to its count), the
  customer's tracker in the app, and stage names on tasks.
- **A new task** takes its title, checklist and photos from the
  project's copy of that stage.
- **Two admins at once:** the list carries a `version`, read with the
  list and saved with it in one transaction; saving from an older one is
  409 `stages.changed`, and the page reloads it.
- **The old one-stage save is retired:** with reordering, a position no
  longer names the same stage, so a tab opened before the release could
  write into the wrong one. It answers 409 `stages.reload`.
- **Payments and commissions** don't refer to stage numbers (checked in
  the code, 2026-12-07): no change. A payment's note ("After panels are
  fixed") is text and stays as typed.
- **The website's overview and Projects board** count each running
  project under the current stage with the same name as the stage it's
  at (the first one, ignoring case). Projects at a stage the list no
  longer has by that name (removed or renamed) are one separate group,
  "Renamed or removed stage". The counts and the drill-down use
  the same rule. The Projects filter takes stages 1 to 20. (First built
  as "only projects on the current list version": one rename then
  emptied the whole board; the owner saw it on 2026-12-07.)
- **Every project stage screen reads the project's copy:** the customer
  page's tracker, Move stage, New task, the installer's task page, the
  customer's tracker and Home in the app. Home's "of N stages" and its
  progress labels come from the copy, built on the server.
- **Leads, quotations, payments, commissions, KYC, attendance:** no
  change. Their endpoints and tables are untouched; their tests must pass
  unchanged before release.

### Data

- `org_stages.position` allows 1 to 20. A company with no rows has the
  7 standard stages. `orgs.stages_version` counts saved changes.
- **One source of truth: the customer.** New `customer_stages` (org,
  customer, position, name, checklist, photos): the project's copy, made
  at KYC approval together with `stage_index = 1`.
  `customers.stage_count` (already 1 to 20) is its count, and
  `customers.stages_version` the company list it came from.
- A migration copies the current list to every customer with a
  `stage_index`, whether or not it has an install row.

### Apps

- **The app is a release check.** On the emulator: 1, 7, 10 and 20
  stages, approving a task at the final stage, and an older project
  after its company reorders. The "moved forward" message after
  approving the final stage is in the app; if it needs fixing, a
  Shorebird patch, asked for first.
- **The website:** Settings → Stages edits the whole list (Add stage,
  Remove, Move up and down, at most 20, at least 1), with a count of
  running projects that keep the old list. New task offers the chosen
  customer's stages.

## API

- `GET /orgs/{org_id}/stages`: any member. The company's current list
  (1 to 20) and its `version`. What new projects will get.
- `PUT /orgs/{org_id}/admin/stages`: admins. Replaces the whole list
  (1 to 20 stages, and the `version` it started from); returns the new
  list. 409 `stages.changed` if someone saved first.
- `PUT /orgs/{org_id}/admin/stages/{index}`: retired, always 409
  `stages.reload`.
- `GET /orgs/{org_id}/admin/customers/{customer_id}/stages`: admins. The
  project's own stages (its copy), for New task. Before KYC approval:
  the company's current list.
- `AdminSettings.stages` (names) stays: the company's current list.
- `Stage.index` and `StageTemplateSet` allow up to 20.
- Creating a task, or moving a project's stage, with `stage_index`
  outside 1 to that project's count is 422 on `stage_index`.
- The Projects filter (`stage`) takes 1 to 20.

## Not in this feature

- More than 20 stages.
- Moving a running project onto a company's new list.
- Templates shared between companies, or a library of them.

## Status

Built 2026-11-23 (always 7). 1 to 20 stages, per-project copies:
spec written and reviewed 2026-12-07 (owner's review added: retired
one-stage save, the customer as the source, older lists grouped apart);
backend and website built 2026-12-07, not yet released.

Notes from building it:

- **Approved customers without a stage number exist** (some were
  approved before stages were stored; the code read them as stage 1).
  The migration copies stages for every approved customer, not only
  those with a stage, or they would have followed the company's new
  list. Found in the live run on the demo data.
- **The overview at 20 stages** keeps to one screen: the stage list
  scrolls inside its card.
- **App release check, still to run before release:** on the emulator,
  1, 7, 10 and 20 stages, approving at the last stage, and an older
  project after a reorder. Known app wording to decide on: approving a
  task at the last stage says "moved … to Stage 7" though the project
  stays there; changing it is a Shorebird patch.

- 2026-12-07: approving a task says "Moved to Stage N" only when the
  project moves; at its last stage it says "Last stage done", and for a
  stage it's already past, "Approved". Server-side text, so no app
  update is needed.
