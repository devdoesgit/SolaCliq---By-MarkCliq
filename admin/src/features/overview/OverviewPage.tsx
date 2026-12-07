import { Link } from 'react-router';
import type { ReviewItem, ReviewQueue } from '../../api/types';
import { useOverview, useSettings } from '../../app/data';
import { useOrg } from '../../app/org';
import {
  Icon,
  PageHeader,
  QueryState,
  Section,
  Stat,
  StatusPill,
  type IconName,
  type Tone,
} from '../../components';
import { formatLongDay, formatPaise, formatWhen } from '../../lib/format';
import { COMMISSION, EXPENSE } from '../../lib/labels';
import { useMe } from '../auth/session';
import { useReview } from '../inbox/queries';
import { CommissionSplit, StageList, WeeklyChart } from './OverviewCharts';

type Kind = 'tasks' | 'registrations' | 'payments' | 'expenses' | 'commissions' | 'leads';

/** The colour a row and its chip wear: its kind's, or a problem's red. */
type Hue = 'tasks' | 'customers' | 'leads' | 'money' | 'problem';

interface Waiting {
  key: string;
  kind: Kind;
  hue: Hue;
  at: string;
  icon: IconName;
  title: string;
  sub: string;
  path: string;
  /** Only where it says more than "waiting for you": everything here is. */
  pill?: { label: string; tone?: Tone };
}

/** Each kind of waiting work, in the sidebar's words, and the page that holds it all. */
const KINDS: { value: Kind; label: string; hue: Hue; path: string }[] = [
  { value: 'tasks', label: 'Tasks', hue: 'tasks', path: 'tasks' },
  {
    value: 'registrations',
    label: 'Customers',
    hue: 'customers',
    path: 'customers',
  },
  { value: 'leads', label: 'Leads', hue: 'leads', path: 'leads' },
  {
    value: 'commissions',
    label: 'Commissions',
    hue: 'money',
    path: 'commissions',
  },
  { value: 'expenses', label: 'Expenses', hue: 'money', path: 'expenses' },
  { value: 'payments', label: 'Payments', hue: 'money', path: 'payments' },
];

/*
  The newest items under the tiles: four always, more as the panel's
  height allows (the CSS shows them); each kind's page has the rest
*/
const NEWEST = 9;

const money = (item: ReviewItem) => (item.amount == null ? '' : ` ${formatPaise(item.amount)}`);
const join = (...parts: (string | undefined)[]) => parts.filter(Boolean).join(' · ');

/** Everything waiting for the admin, as one list, oldest first. */
function waitingOf(queue: ReviewQueue): Waiting[] {
  const rows: Waiting[] = [
    ...queue.tasks.map((t): Waiting => {
      const problem = t.status === 'problem';
      const reply = t.status === 'reply';
      return {
        key: `t${t.id}`,
        kind: 'tasks',
        hue: problem ? 'problem' : 'tasks',
        at: t.at,
        icon: problem ? 'alert' : reply ? 'info' : 'check',
        title: problem ? 'Problem reported' : reply ? 'Installer replied' : 'Review proof',
        sub: join(t.title, t.person),
        path: `tasks/${t.id}`,
        pill: problem
          ? { label: 'Problem', tone: 'warning' }
          : reply
            ? { label: 'Replied', tone: 'accent' }
            : undefined,
      };
    }),
    ...queue.registrations.map((r): Waiting => ({
      key: `r${r.id}`,
      kind: 'registrations',
      hue: 'customers',
      at: r.at,
      icon: 'customers',
      title: 'New customer',
      sub: join(r.title, r.person && `by ${r.person}`),
      path: `customers/${r.id}`,
    })),
    ...queue.payments.map((p): Waiting => ({
      key: `p${p.id}`,
      kind: 'payments',
      hue: 'money',
      at: p.at,
      icon: 'payments',
      title: `Payment to confirm${money(p)}`,
      sub: join(p.person, p.title),
      path: 'payments?status=claimed',
      pill: { label: 'Says paid', tone: 'warning' },
    })),
    ...queue.expenses.map((e): Waiting => ({
      key: `e${e.id}`,
      kind: 'expenses',
      hue: 'money',
      at: e.at,
      icon: 'expenses',
      title: `Expense${money(e)}`,
      sub: join(e.person, e.title),
      path: `expenses/${e.id}`,
      pill: e.status === 'approved' ? EXPENSE.approved : undefined,
    })),
    ...queue.commissions.map((c): Waiting => {
      const payable = c.status === 'payable';
      return {
        key: `c${c.id}`,
        kind: 'commissions',
        hue: 'money',
        at: c.at,
        icon: 'commissions',
        title: `${payable ? 'Commission payable' : 'Commission to approve'}${money(c)}`,
        sub: join(c.person, c.title),
        path: `commissions?status=${c.status}`,
        pill: payable ? COMMISSION.payable : undefined,
      };
    }),
    ...queue.leads.map((l): Waiting => ({
      key: `l${l.id}`,
      kind: 'leads',
      hue: 'leads',
      at: l.at,
      icon: 'leads',
      title: 'New lead',
      sub: join(l.title, l.person),
      path: `leads/${l.id}`,
    })),
  ];
  return rows.sort((a, b) => Date.parse(a.at) - Date.parse(b.at));
}

/*
  Home (W5): everything an owner checks, on one screen
  ----------------------------------------------------------------------
  - the numbers on a dark band, then three panels: what needs you, how
    work and money are moving, and where the projects stand
  - on a wide screen it fills the window and only a panel's list
    scrolls; narrower, it reads top to bottom
*/
export function OverviewPage() {
  const { orgId, name, to } = useOrg();
  const { data: me } = useMe();
  const review = useReview(orgId);
  const overview = useOverview(orgId);
  const settings = useSettings(orgId);
  const now = new Date();
  const first = me?.name.trim().split(/\s+/)[0] ?? '';

  return (
    <div className="dash">
      <PageHeader
        title={first ? `Welcome, ${first}` : 'Welcome'}
        meta={`${name} · ${formatLongDay(now)}`}
        actions={
          <Link className="sc-btn sc-btn-primary sc-btn-compact" to={to('tasks/new')}>
            <Icon name="plus" size={16} />
            <span>New task</span>
          </Link>
        }
      />
      <QueryState query={overview}>
        {(o) => (
          <div className="stats stats-band">
            <Stat
              dot="sun"
              label="Installs running"
              value={o.installs_running}
              sub={`across ${o.by_stage.length} stages`}
              to={to('projects')}
            />
            <Stat
              dot="success"
              label="Handed over"
              value={o.finished_by_week.reduce((sum, w) => sum + w.count, 0)}
              sub="in the last 4 weeks"
            />
            <Stat
              dot="success"
              label="Collected this month"
              value={formatPaise(o.collected_this_month)}
              sub="advances and instalments"
              to={to('payments?status=paid')}
            />
            <Stat
              dot="tan"
              label="To collect"
              value={formatPaise(o.to_collect)}
              sub="asked for, not yet confirmed"
              to={to('payments?status=due')}
            />
          </div>
        )}
      </QueryState>
      <div className="dash-grid">
        <QueryState query={review}>
          {(queue) => <NeedsYou rows={waitingOf(queue)} to={to} now={now} />}
        </QueryState>
        {overview.data && (
          <>
            <div className="dash-col">
              <Section title="Installs finished per week">
                <WeeklyChart weeks={overview.data.finished_by_week} />
              </Section>
              <Section title="Commissions">
                <CommissionSplit totals={overview.data.commissions} to={to} />
              </Section>
            </div>
            <Section
              title="Projects by stage"
              aside={`${overview.data.installs_running} running`}
              className="dash-stages"
            >
              <StageList
                counts={overview.data.by_stage}
                older={overview.data.on_older_list}
                names={settings.data?.stages}
                to={to}
              />
            </Section>
          </>
        )}
      </div>
    </div>
  );
}

/*
  What waits for the admin: a tile per kind, opening the page that holds
  it all, then the newest few. Nothing scrolls inside: the pages do that.
*/
function NeedsYou({ rows, to, now }: { rows: Waiting[]; to: (path: string) => string; now: Date }) {
  const kinds = KINDS.map((k) => ({ ...k, count: rows.filter((r) => r.kind === k.value).length }));
  const newest = rows.slice(-NEWEST).reverse();

  return (
    <Section
      title="Needs you"
      aside={rows.length ? `${rows.length} waiting` : undefined}
      className="needs-you"
    >
      {rows.length === 0 ? (
        <p className="empty">Nothing is waiting for you.</p>
      ) : (
        <>
          <ul className="kind-tiles">
            {kinds
              .filter((k) => k.count > 0)
              .map((k) => (
                <li key={k.value}>
                  <Link className={`kind-tile hue-${k.hue}`} to={to(k.path)}>
                    <span className="kind-tile-count">{k.count}</span>
                    <span className="kind-tile-label">{k.label}</span>
                  </Link>
                </li>
              ))}
          </ul>
          <h3 className="needs-you-newest">Newest</h3>
          <ul className="rows">
            {newest.map((row) => (
              <li key={row.key}>
                <Link className="row" to={to(row.path)}>
                  <span className={`row-icon hue-${row.hue}`}>
                    <Icon name={row.icon} size={17} />
                  </span>
                  <span className="cell-main row-main">
                    <span className="row-title">{row.title}</span>
                    <span className="cell-sub">{row.sub}</span>
                  </span>
                  <span className="row-side">
                    {row.pill && <StatusPill {...row.pill} />}
                    <span className="row-when">{formatWhen(row.at, now)}</span>
                  </span>
                  <span className="row-chevron">
                    <Icon name="chevron" />
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        </>
      )}
    </Section>
  );
}
