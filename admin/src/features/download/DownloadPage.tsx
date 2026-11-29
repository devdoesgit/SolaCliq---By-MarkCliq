import { useEffect, useState } from 'react';
import { Link } from 'react-router';
import brandScreen from '../../assets/download/solacliq-brand@2x.png';
import expenseScreen from '../../assets/download/solacliq-expense@2x.png';
import installScreen from '../../assets/download/solacliq-install@2x.png';
import icon from '../../assets/solacliq-icon.svg';
import { APP_NAME } from '../../config';
import { formatDay } from '../../lib/format';
import { APP_RELEASE, DOWNLOAD_PAGE_URL } from './release';
import './download.css';

/** The QR code and its print copy, made once from DOWNLOAD_PAGE_URL (`public/`). */
const QR_SVG = '/solacliq-app-qr.svg';
const QR_PNG = '/solacliq-app-qr.png';

const ROLES = [
  {
    who: 'Installers',
    what: 'See the day’s tasks, add proof photos that carry the place and time, and send expenses with the receipt.',
  },
  {
    who: 'Sales agents',
    what: 'Register a customer on site with their documents, follow their KYC, and see the commission you’ve earned.',
  },
  {
    who: 'Homeowners',
    what: 'Follow your install stage by stage, see what’s paid and what’s next, and pay by UPI.',
  },
] as const;

const SCREENS = [
  { src: installScreen, caption: 'A homeowner’s install' },
  { src: expenseScreen, caption: 'An installer’s expense' },
  { src: brandScreen, caption: 'Your company’s logo inside' },
] as const;

/*
  The app's download page (F13), public: what the vendor's people get
  from the link or the QR code a vendor shares. It makes no API calls
  and shows nothing personal; the APK comes from the public R2 bucket.
*/
export function DownloadPage() {
  const [copied, setCopied] = useState(false);

  useEffect(() => {
    const before = document.title;
    document.title = `Get the ${APP_NAME} app`;
    return () => {
      document.title = before;
    };
  }, []);

  useEffect(() => {
    if (!copied) return;
    const reset = window.setTimeout(() => setCopied(false), 3000);
    return () => window.clearTimeout(reset);
  }, [copied]);

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(DOWNLOAD_PAGE_URL);
      setCopied(true);
    } catch {
      // No clipboard (an old browser, or not allowed): the link is on
      // screen to select by hand.
    }
  };

  const facts = `Version ${APP_RELEASE.version}, ${APP_RELEASE.sizeMb} MB, Android ${APP_RELEASE.minAndroid} or newer`;

  return (
    <div className="dl">
      <header className="dl-hero">
        <div className="dl-hero-inner">
          <div className="dl-hero-copy">
            <p className="dl-app">
              <img src={icon} alt="" width={44} height={44} />
              <span>{APP_NAME} for Android</span>
            </p>
            <h1 className="dl-title">Every solar install, on your phone.</h1>
            <p className="dl-lede">
              Your solar company runs its installs on {APP_NAME}. Installers, sales agents and
              homeowners all use this one app, and each sees what their company has given them.
            </p>
            <div className="dl-get">
              <a className="dl-button" href={APP_RELEASE.url}>
                <DownloadGlyph />
                Download for Android
              </a>
              <p className="dl-facts">
                {facts}. Released {formatDay(APP_RELEASE.released)}.
              </p>
            </div>
          </div>
          <figure className="dl-ticket" aria-label="QR code for this page">
            <img src={QR_SVG} alt="" width={240} height={240} />
            <figcaption>
              On a computer? Point your phone’s camera at the code to open this page there.
            </figcaption>
          </figure>
        </div>
      </header>

      <main className="dl-main">
        <section className="dl-section" aria-labelledby="dl-roles">
          <h2 id="dl-roles" className="dl-h2">
            What you’ll do in it
          </h2>
          <dl className="dl-roles">
            {ROLES.map((role) => (
              <div key={role.who} className="dl-role">
                <dt>{role.who}</dt>
                <dd>{role.what}</dd>
              </div>
            ))}
          </dl>
          <div className="dl-screens" role="group" aria-label="App screens" tabIndex={0}>
            {SCREENS.map((screen) => (
              <figure key={screen.caption}>
                <img src={screen.src} alt="" width={400} height={400} loading="lazy" />
                <figcaption>{screen.caption}</figcaption>
              </figure>
            ))}
          </div>
          <p className="dl-note">Illustrative screens, sample data.</p>
        </section>

        <section className="dl-section" aria-labelledby="dl-install">
          <h2 id="dl-install" className="dl-h2">
            Install it in three steps
          </h2>
          <ol className="dl-steps">
            <li>
              <h3>Download the app</h3>
              <p>
                Tap Download for Android above. Chrome says “File might be harmful” for every app
                that isn’t from the Play Store: tap Download anyway. It’s {APP_RELEASE.sizeMb} MB,
                so Wi-Fi is kinder to your data.
              </p>
            </li>
            <li>
              <h3>Allow the install</h3>
              <p>
                Open the file. The first time, Android stops to ask: tap Settings, turn on Allow
                from this source, go back and open the file again. If Play Protect suggests a scan,
                tap Scan app, then Install.
              </p>
            </li>
            <li>
              <h3>Set up your account</h3>
              <p>
                Open {APP_NAME} and tap Set up your account. Use the email your company gave us: we
                email you a 6-digit code, and you choose your password.
              </p>
            </li>
          </ol>
          <p className="dl-note">On an iPhone? {APP_NAME} is Android only for now.</p>
        </section>
      </main>

      <section className="dl-share" aria-labelledby="dl-share">
        <div className="dl-share-inner">
          <div className="dl-share-copy">
            <h2 id="dl-share" className="dl-h2">
              Sharing it with your team?
            </h2>
            <p>
              Send this link, or print the QR code for the office and the site van. Both always open
              this page, so they show the newest app.
            </p>
            <div className="dl-link">
              <code>{DOWNLOAD_PAGE_URL.replace('https://', '')}</code>
              <button type="button" className="dl-copy" onClick={() => void copy()}>
                {copied ? 'Copied' : 'Copy link'}
              </button>
              <span className="visually-hidden" aria-live="polite">
                {copied ? 'Link copied' : ''}
              </span>
            </div>
            <p className="dl-files">
              <a href={QR_PNG} download="SolaCliq-app-QR.png">
                Download the QR code
              </a>
              <a href={QR_SVG} download="SolaCliq-app-QR.svg">
                QR code for printing (SVG)
              </a>
            </p>
          </div>
          <img className="dl-share-qr" src={QR_SVG} alt="" width={180} height={180} />
        </div>
      </section>

      <footer className="dl-footer">
        <span>{APP_NAME} by MarkCliq. Questions about your account? Ask your company’s admin.</span>
        <span className="dl-footer-links">
          <Link to="/terms">Terms of Use</Link>
          <Link to="/privacy">Privacy Policy</Link>
        </span>
      </footer>
    </div>
  );
}

/** An arrow into a tray: the one glyph the site's icon set doesn't have. */
function DownloadGlyph() {
  return (
    <svg
      className="dl-glyph"
      viewBox="0 0 24 24"
      width="22"
      height="22"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <path d="M12 4v11M7 10.5l5 5 5-5M5 20h14" />
    </svg>
  );
}
