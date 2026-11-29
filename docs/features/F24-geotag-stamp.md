# F24 Geotagged proof photos

An installer's proof photo carries where and when it was taken, on the
image itself, like GPS camera apps. The subsidy portal, DISCOM
inspectors and anyone the photo is forwarded to can see it without
SolaCliq. Asked by the owner on 2026-11-29 ("when a site installer
clicks a picture it needs to be geotagged"); visible stamp plus EXIF
chosen the same day.

Today (F6) the app already records the position, accuracy, time and
the fake-location flag at capture and sends them with the photo; the
admin website shows them on the task page. The image file itself says
nothing.

## Rules

- **Only proof photos**, from the proof camera. Not receipts, KYC or
  logos.
- **Stamped on the phone, right after capture, before upload.** The
  stamped photo is the only one kept and uploaded; there is no
  unstamped copy. The server never sees the image (uploads go straight
  to R2), so nothing changes on the backend.
- **The stamp** follows the owner's reference (a "GPS Map Camera"
  photo, 2026-11-29): a rounded, dark translucent box across the bottom
  of the photo, sized to its width, with white Inter text:
  - No map (owner, 2026-11-29: "we dont need to burn the map"): these
    lines, left-aligned:
    1. City, state, country (e.g. `Mohali, Punjab, India`), larger
    2. The full address with PIN code
    3. `Lat 30.704600°`
    4. `Long 76.717900°` (6 decimals, as the reference)
    5. `29/11/26 11:42 AM GMT +05:30`: the phone's time at capture
  - Above the box on the right, a badge with the company's logo (F15)
    and name, where the reference shows the camera app's name. No logo:
    the name alone.
  - No address found: lines 1–2 are left out, the rest stays.
  - Not on the stamp: accuracy, the slot's name, the customer's name
    (none are on the reference; accuracy stays in EXIF and the record).
- **Address:** from the phone's own geocoder (below). Offline, failed,
  late or no Google Play services: no address lines; the photo is never
  held back for them.
- **EXIF:** GPS latitude, longitude, the capture time
  (`DateTimeOriginal`), and the accuracy as horizontal positioning
  error. The same values as the stamp and as sent to the API.
- **The values are the ones already captured** (`CaptureFix`), so the
  stamp, EXIF and the record always agree.
- **Also not on the stamp:** the fake-location flag (the server stores
  it and judges nothing, as now), the installer's name.
- The installer sees the stamped photo in the task's photo grid.

## API

No change. `POST /orgs/{org_id}/uploads` and the photo endpoint are as
in F6; the uploaded bytes are the stamped JPEG.

## Mobile

- After `takePicture()`, before `addPhoto`: draw the photo and the
  box with Flutter's canvas (Inter is bundled), encode as JPEG at
  quality 85 with the EXIF, replace the camera's file with it, and
  upload that. The shutter stays busy while it runs. If stamping
  fails, nothing is uploaded and the shutter is ready again.
- Expected size: about the same as now (720p, ~300 KB).
- Built in `lib/tasks/stamp/`: `SiteLookup` (the phone's geocoder),
  `StampText` (the words), `PhotoStamper` (drawing with Flutter's
  canvas; JPEG and EXIF with the `image` package, MIT, in a background
  isolate).

## Website

Nothing to build: the task page shows the uploaded photo, which now
carries the stamp.

## Acceptance checks

- A proof photo taken on the emulator with a set location shows the
  box with those coordinates, the address (online), the time with
  GMT +05:30, and the company badge, laid out as the reference.
- `exiftool` on the uploaded file shows the same GPS and time.
- With the network off, the photo is stamped without an address and
  uploads when the task syncs, as today.
- Unit tests: the stamp's lines from a `CaptureFix` (6 decimals, signs,
  IST), and EXIF values.

## Address lookup (decided 2026-11-29)

- **Android's built-in geocoder** (`android.location.Geocoder`, through
  the `geocoding` package, MIT), backed by Google Play services: no
  key, no account, no cost. Owner, 2026-11-29: "built in sounds good".
- Text only: the area (city or district, state, country) and Android's
  formatted address line, which carries the PIN code.
- **One lookup per site.** A place found within 100 m of an earlier one,
  while the app is open, is reused. It starts as soon as the camera has
  a position, so the photo isn't held back. Each lookup has 3 seconds;
  nothing found is tried again on the next photo.
- Off in the demo build, which never goes online.
- **Why not a map, or Google's or Ola's APIs** (read 2026-11-29): both
  providers' terms restrict keeping their map images and results
  (Google: no caching beyond what its terms allow; Ola: no derivative
  works, no passing its content to others). Dropping the map removed
  most of that; the built-in geocoder removed the key and the billing
  account. Its own terms weren't read: the stamp keeps a short address
  string, as GPS camera apps do.
- The phone sends the position to Google (Play services) for the
  address; `data-policy.md` says so.

## Status

Spec written 2026-11-29; built the same day (`lib/tasks/stamp/`). The
full app suite passes (423 tests). Checked on the emulator (2026-11-29):
a 720x1280 camera shot at 30.70460 N, 76.71790 E is stamped upright with
"Sahibzada Ajit Singh Nagar, Punjab, India", "418-A, Sector 71,
Sahibzada Ajit Singh Nagar, Punjab 160059, India", Lat, Long, time and
the company badge; its EXIF has the GPS, ±5 m, the time and +05:30; the
task's grid shows it. See `docs/features.md`.
