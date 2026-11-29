# SolaCliq

SolaCliq is MarkCliq's product for **solar EPC vendors**: one app to manage their
customers, field workers and agents. It falls under MarkCliq's Custom SaaS and
Lead Management offerings, built for the Solar EPC vertical.

Agency context (who MarkCliq is, offerings, clients, team, brand) is shared with
the website repo and imported here. It is read from `~/Desktop/MarkCliq`; if
that repo moves, update this path.

@../MarkCliq/AGENCY.md

## Project

- Separate repo from the website (`~/Desktop/MarkCliq`). Never add SolaCliq code
  there, and never reach into the website repo except to read `AGENCY.md`.
- Timeline: **one month**, starting 2026-10-18. Scope accordingly — an MVP solar
  vendors can actually use, not a platform.
- Builders: Claude writes all three parts (Rust backend, Flutter mobile
  app, React admin website); the owner reviews. Since 2026-11-14 for the
  backend.

## Layout

One repo, three parts sharing one API contract. Each part has its own
`CLAUDE.md` with its rules and screens or modules.

| Folder | What | Users | Built by |
|---|---|---|---|
| `api/` | OpenAPI contract (`openapi.yaml`) | — | Claude drafts, owner reviews |
| `backend/` | Rust API, Postgres, R2 | — | Claude, owner reviews |
| `mobile/` | Flutter app | Workers, agents, customers | Claude |
| `admin/` | React + Vite website | Org admins, platform admin | Claude |
| `marketing/` | Website graphics of the app (Stageshow) | Vendors, on markcliq.com | Claude |

## Records

Keep these current. They are the record of what SolaCliq is and why.

- `docs/product.md`: what the product does, roles, rules.
- `docs/architecture.md`: stack, hosting, API contract and conventions,
  design patterns, distribution, tooling.
- `docs/features.md`: feature list, build order and status.
- `docs/features/F<n>-<name>.md`: spec and notes for each feature, written
  when it starts.
- `docs/decisions.md`: dated log of decisions and their reasons.
- `docs/data-policy.md`: how data is handled (isolation, files, KYC,
  encryption, retention), one place to discuss with clients. Update it
  with any change to those rules.
- `docs/backend-handoff.md`: what the mobile app needs from the API, in
  build order, with the rules behind each endpoint.
- `docs/backend-phases.md`: that work in phases, each with how to test
  it and when it's done.
- `questioner.md`: open questions for the pilot vendor. Nothing in it is
  settled.
- Design system: `design/tokens.json` is the source of truth for the
  mobile app and the admin website; `make tokens` generates both.
  The mobile app follows the "iOS v2" design (SolaCliq Login canvas,
  https://claude.ai/artifact/8nC3HVvyGMq7v2wf3gVGUZ, pages "v2 · 1" to
  "v2 · 4"; a copy of each screen is in `design/ios-v2/`); the tokens hold
  its values. The published design system,
  https://claude.ai/artifact/DHZ36BtTE4ZCxGNoUbxSbN, still shows the old
  markcliq.com version; republish it from the tokens before relying on it.

## How we work

- **Feature by feature.** Build one feature from `docs/features.md` at a
  time, with limited, focused scope. Finish and test it before starting the
  next. Don't add anything a feature's spec doesn't list; suggest it instead.
- **Spec first.** Before code, write the feature's spec and its endpoints in
  `api/openapi.yaml`; the owner reviews both.
- **Keep the record.** When a decision is made, add it to `decisions.md` and
  update the doc it affects. When a feature is finished, update its status
  and notes.
- **Ask before shipping.** Shorebird patches and APK releases reach real
  users; confirm with the owner each time.

## Conventions

- Brand: the mobile app follows the **iOS v2** design: Inter (bundled,
  OFL), warm tinted backgrounds per role, sun accent, rounded white cards
  and pill buttons. `design/tokens.json` holds the values; apps generate
  theirs from it with `make tokens`. Deviations exist only where field use
  or accessibility needs them (WCAG AA contrast, 48px targets), and are
  noted on the token. The admin website follows the canvas's own admin
  screens (page "v2 · 5 Admin web", copied to `design/ios-v2/5-admin/`),
  not just the tokens, since 2026-11-23: open the artboard before
  building or changing a screen, and compare a screenshot with it after.
  Since 2026-11-29 a calmer refresh sits over the artboards and wins
  where they differ (`docs/features/admin-website.md`).
- Mobile: every interactive widget gets a `Key` and a Semantics label, so
  Claude can find and tap it through mobile-mcp and it is accessible to users.
- Money is integer paise everywhere. Never floats.
- Any data shown in demos or screenshots that is not real must be labelled
  illustrative — same rule as the website.
