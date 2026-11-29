# F13 Distribution and updates

How a vendor's installers, agents and customers get the Android app,
and how they get the next one. Until the Play Store (about three months,
`decisions.md`), the app is a signed APK MarkCliq hosts itself.

Shorebird patches (Dart changes) already reach phones on their own: set
up 2026-11-24, first used on release 1.0.0+1 on 2026-11-30. This feature
is the rest.

## Part 1: the download page (2026-11-30)

**`solacliq.markcliq.com/app`**, public, no log in. It speaks to the
vendor's people who were sent the link or the QR code ("your company uses
SolaCliq, get the app"), and looks like a campaign rather than a form.
Owner, 2026-11-30: "build the page beautifully like a campaign/marketing
ad for vendors".

- **Hero:** the sun's colour, like the log in pages. What the app is, one
  big "Download for Android" button with the version, size and the
  oldest Android it runs on. On a computer, a large QR code beside it to
  scan with the phone.
- **Who uses it:** installers, sales agents and homeowners, each in two
  or three plain lines of what they do in the app, with three app
  graphics from `marketing/media` (install tracker, an expense, the
  company's logo inside). They hold sample data, so they carry the
  caption "Illustrative screens, sample data."
- **Install in three steps:** download, allow the install when Android
  asks, open and log in with the email the company used ("Set up your
  account"). iPhone: not yet. The steps name the prompts a phone really
  shows (tried on the emulator from this page, 2026-11-30): Chrome's
  "File might be harmful" for any app outside the Play Store (Download
  anyway); Android's "not allowed to install unknown apps from this
  source" (Settings, Allow from this source, then open the file again:
  going back doesn't resume it); Play Protect's "App scan recommended"
  for an app it hasn't seen (Scan app, which answered "This app looks
  safe", then Install).
- **For the vendor:** the link to copy and the QR code to download
  (SVG for print, PNG for WhatsApp). One QR for every company: it
  points at this page.
- **The APK** lives in a **public R2 bucket** (owner, 2026-11-30), so
  downloads never touch the server: bucket `solacliq-downloads`, one
  file per version (`SolaCliq-1.0.1+2.apk`, linked as `%2B2`), never
  overwritten. Served from its r2.dev address
  (`pub-c78bfc6157ba41a6904f4689bdd2b634.r2.dev`) because markcliq.com's
  DNS is at Spaceship and an R2 custom domain needs the zone on
  Cloudflare; Cloudflare rate-limits r2.dev, which is fine for the
  pilot. When the DNS moves, `download.solacliq.markcliq.com` replaces
  it in one line, and nothing shared changes (the QR points at the
  page). The page links the version in
  `admin/src/features/download/release.ts`, changed with each app
  release.
- Nothing personal is shown or collected; the page makes no API calls.

### To set up (owner, once)

1. Cloudflare R2: a bucket `solacliq-downloads` with its Public
   Development URL on (done 2026-11-30).
2. Upload `SolaCliq-1.0.1+2.apk` to it (done 2026-11-30).

## Part 2: updates and links (next)

- `latest.json` beside the APKs (version, build number, link, `required`);
  the app checks it on start and offers "Update", which opens this page.
  `required` blocks versions too old to work.
- The invite and "registered you" emails link to this page instead of
  "get it from your company".
- The admin website shows the QR on Team ("Ask your team to scan this").

Not in F13: the Play Store listing, iOS.

## Status

Part 1 built 2026-11-30; waiting for the bucket.
