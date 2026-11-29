/*
  The Android app the download page hands out (F13)
  ----------------------------------------------------------------------
  - change with each app release (a Shorebird release, not a patch):
    the version, the date, the size, and upload the APK under its name
  - the APKs live in the public R2 bucket `solacliq-downloads`, one file
    per version, never overwritten, so a link once shared keeps working
  - served from the bucket's r2.dev address for now: markcliq.com's DNS
    is at Spaceship, and a custom domain needs it on Cloudflare. Only this
    file changes when it moves; the QR code points at the page
*/
export const APP_RELEASE = {
  version: '1.0.1',
  /** India date it was released. */
  released: '2026-11-30',
  sizeMb: 73,
  /** The oldest Android it installs on (minSdk 24). */
  minAndroid: '7',
  url: 'https://pub-c78bfc6157ba41a6904f4689bdd2b634.r2.dev/SolaCliq-1.0.1%2B2.apk',
} as const;

/** Where the QR code and every shared link point: this page. */
export const DOWNLOAD_PAGE_URL = 'https://solacliq.markcliq.com/app';
