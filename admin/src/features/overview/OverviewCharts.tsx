import { useId, useState } from 'react';
import { Link } from 'react-router';
import { formatPaise, formatShortDate } from '../../lib/format';

/*
  The overview's two charts, drawn as SVG: sizes are data, and the CSP
  allows no style attributes in markup, so colours come from classes
*/

// The weekly chart's drawing box, about its card's size so text reads true.
const W = 320;
const H = 210;
// Left and bottom hold the ticks and the axes' captions.
const PAD = { top: 44, right: 14, bottom: 46, left: 40 };

interface Point {
  x: number;
  y: number;
}

/*
  A smooth line through the points that never overshoots them
  (monotone cubic, Fritsch–Carlson): a week of 0 stays on the floor
*/
function smooth(points: Point[]): string {
  if (points.length < 2) return '';
  const n = points.length;
  const slope = points.slice(1).map((p, i) => (p.y - points[i].y) / (p.x - points[i].x));
  const tangent = points.map((_, i) => {
    if (i === 0) return slope[0];
    if (i === n - 1) return slope[n - 2];
    if (slope[i - 1] * slope[i] <= 0) return 0;
    return (slope[i - 1] + slope[i]) / 2;
  });
  let d = `M ${points[0].x} ${points[0].y}`;
  for (let i = 0; i < n - 1; i++) {
    const a = points[i];
    const b = points[i + 1];
    const third = (b.x - a.x) / 3;
    d += ` C ${a.x + third} ${a.y + tangent[i] * third}, ${b.x - third} ${b.y - tangent[i + 1] * third}, ${b.x} ${b.y}`;
  }
  return d;
}

/** The top of the scale: a round number at or above the most, at least 4. */
function ceiling(most: number): number {
  const step = most <= 4 ? 1 : most <= 10 ? 2 : most <= 50 ? 10 : 50;
  return Math.max(4, Math.ceil(most / step) * step);
}

const DAY_MS = 86_400_000;

/** A week's first day (`2026-11-23`) as the axis shows it: `23 Nov`. */
const weekStart = (from: string) => formatShortDate(`${from}T06:30:00Z`);

/** The whole week: `23–29 Nov`, or `30 Nov – 6 Dec` across a month. */
function weekRange(from: string): string {
  const start = new Date(`${from}T06:30:00Z`);
  const end = new Date(start.getTime() + 6 * DAY_MS);
  const [first, last] = [formatShortDate(start), formatShortDate(end)];
  return first.split(' ')[1] === last.split(' ')[1]
    ? `${first.split(' ')[0]}–${last}`
    : `${first} – ${last}`;
}

/** Installs handed over per week: a line, its area, a dot per week. */
export function WeeklyChart({ weeks }: { weeks: { from: string; count: number }[] }) {
  const [active, setActive] = useState<number | null>(null);
  const gradient = `weekly-${useId().replace(/[^a-zA-Z0-9]/g, '')}`;

  if (weeks.every((w) => w.count === 0)) {
    return (
      <p className="bars-empty muted">
        No installs handed over in the last four weeks. Each week&apos;s count shows here.
      </p>
    );
  }

  const top = ceiling(Math.max(...weeks.map((w) => w.count)));
  const ticks = [0, top / 4, top / 2, (top * 3) / 4, top];
  const innerW = W - PAD.left - PAD.right;
  const innerH = H - PAD.top - PAD.bottom;
  const floor = PAD.top + innerH;
  const xOf = (i: number) =>
    PAD.left + (weeks.length === 1 ? innerW / 2 : (i / (weeks.length - 1)) * innerW);
  const yOf = (count: number) => floor - (count / top) * innerH;
  const points = weeks.map((w, i) => ({ x: xOf(i), y: yOf(w.count) }));
  const line = smooth(points);
  const area = `${line} L ${points.at(-1)!.x} ${floor} L ${points[0].x} ${floor} Z`;
  const shown = active === null ? null : { ...points[active], week: weeks[active], i: active };

  return (
    <svg
      className="weekly"
      viewBox={`0 0 ${W} ${H}`}
      role="img"
      aria-label={`Installs finished per week: ${weeks
        .map((w) => `${weekRange(w.from)}, ${w.count}`)
        .join('; ')}`}
      onMouseLeave={() => setActive(null)}
    >
      <defs>
        <linearGradient id={gradient} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" className="weekly-fill-top" />
          <stop offset="100%" className="weekly-fill-bottom" />
        </linearGradient>
      </defs>
      {ticks.map((t) => (
        <g key={t}>
          <line className="weekly-grid" x1={PAD.left} x2={W - PAD.right} y1={yOf(t)} y2={yOf(t)} />
          <text className="weekly-tick" x={PAD.left - 10} y={yOf(t) + 4} textAnchor="end">
            {Number.isInteger(t) ? t : ''}
          </text>
        </g>
      ))}
      <path d={area} fill={`url(#${gradient})`} />
      <path className="weekly-line" d={line} />
      {weeks.map((w, i) => (
        <text
          key={w.from}
          className="weekly-tick"
          x={xOf(i)}
          y={floor + 18}
          textAnchor={i === 0 ? 'start' : i === weeks.length - 1 ? 'end' : 'middle'}
        >
          {weekStart(w.from)}
        </text>
      ))}
      <text className="weekly-caption" x={PAD.left + innerW / 2} y={H - 4} textAnchor="middle">
        Week starting
      </text>
      <text
        className="weekly-caption"
        transform={`translate(11 ${PAD.top + innerH / 2}) rotate(-90)`}
        textAnchor="middle"
      >
        Installs
      </text>
      {shown && <line className="weekly-guide" x1={shown.x} x2={shown.x} y1={shown.y} y2={floor} />}
      {points.map((p, i) => (
        // The week's column and its dot answer the pointer anywhere in it.
        <g key={weeks[i].from} onMouseEnter={() => setActive(i)}>
          <rect
            className="weekly-hit"
            x={p.x - innerW / (2 * Math.max(1, weeks.length - 1))}
            y={PAD.top}
            width={innerW / Math.max(1, weeks.length - 1)}
            height={innerH}
          />
          <circle
            className={i === active ? 'weekly-dot is-active' : 'weekly-dot'}
            cx={p.x}
            cy={p.y}
            r={i === active ? 7 : 5}
            tabIndex={0}
            aria-label={`${weekRange(weeks[i].from)}: ${weeks[i].count} installs`}
            onFocus={() => setActive(i)}
            onBlur={() => setActive(null)}
          />
        </g>
      ))}
      {shown && (
        <g className="weekly-tip" aria-hidden="true">
          <rect
            x={Math.min(Math.max(shown.x - 56, 0), W - 112)}
            y={shown.y - 50}
            width="112"
            height="38"
            rx="9"
          />
          <text x={Math.min(Math.max(shown.x, 56), W - 56)} y={shown.y - 35} textAnchor="middle">
            {weekRange(shown.week.from)}
          </text>
          <text
            className="weekly-tip-value"
            x={Math.min(Math.max(shown.x, 56), W - 56)}
            y={shown.y - 18}
            textAnchor="middle"
          >
            {shown.week.count} {shown.week.count === 1 ? 'install' : 'installs'}
          </text>
        </g>
      )}
    </svg>
  );
}

/** Where along the way a stage is: early, under way, or nearly done. */
function phase(i: number, n: number) {
  const at = n <= 1 ? 1 : i / (n - 1);
  return at === 1 ? 'late' : at < 0.34 ? 'early' : 'mid';
}

/** How many projects stand at each stage; each opens those projects. */
export function StageList({
  counts,
  older = 0,
  names,
  to,
}: {
  counts: number[];
  /** Projects at a stage the current list no longer has by name (F19). */
  older?: number;
  names?: string[];
  to: (path: string) => string;
}) {
  const most = Math.max(1, older, ...counts);
  return (
    <ol className="stages">
      {counts.map((count, i) => {
        const name = names?.[i] ?? `Stage ${i + 1}`;
        return (
          <li key={i}>
            <Link className="stages-row" to={to(`projects?stage=${i + 1}`)}>
              <span className={`stages-step phase-${phase(i, counts.length)}`}>{i + 1}</span>
              <span className="stages-name">{name}</span>
              <span className="stages-count">
                {count}
                <span className="visually-hidden"> {count === 1 ? 'project' : 'projects'}</span>
              </span>
              <svg className="stages-track" height="8" aria-hidden="true">
                <rect className="track" width="100%" height="8" rx="4" />
                {count > 0 && (
                  <rect
                    className={`stages-fill phase-${phase(i, counts.length)}`}
                    width={`${Math.max(4, (count / most) * 100)}%`}
                    height="8"
                    rx="4"
                  />
                )}
              </svg>
            </Link>
          </li>
        );
      })}
      {older > 0 && (
        <li>
          <Link className="stages-row" to={to('projects?stage=older')}>
            <span className="stages-step phase-older" aria-hidden="true">
              ⋯
            </span>
            <span className="stages-name" title="Projects at a stage that was renamed or removed">
              Renamed or removed
            </span>
            <span className="stages-count">
              {older}
              <span className="visually-hidden"> {older === 1 ? 'project' : 'projects'}</span>
            </span>
            <svg className="stages-track" height="8" aria-hidden="true">
              <rect className="track" width="100%" height="8" rx="4" />
              <rect
                className="stages-fill phase-older"
                width={`${Math.max(4, (older / most) * 100)}%`}
                height="8"
                rx="4"
              />
            </svg>
          </Link>
        </li>
      )}
    </ol>
  );
}

interface CommissionTotals {
  in_review: number;
  waiting: number;
  payable: number;
  paid_this_month: number;
}

/*
  Where the agents' commission stands: one bar split by status, then
  each status's amount, opening that list. Paid counts this month only.
*/
export function CommissionSplit({
  totals,
  to,
}: {
  totals: CommissionTotals;
  to: (path: string) => string;
}) {
  const parts = [
    { key: 'review', label: 'Needs you', amount: totals.in_review, status: 'in_review' },
    { key: 'waiting', label: 'Waiting for advance', amount: totals.waiting, status: 'approved' },
    { key: 'payable', label: 'Payable', amount: totals.payable, status: 'payable' },
    { key: 'paid', label: 'Paid this month', amount: totals.paid_this_month, status: 'paid' },
  ];
  const total = parts.reduce((sum, p) => sum + p.amount, 0);
  if (total === 0) return <p className="empty">No commission yet.</p>;
  const owed = totals.in_review + totals.waiting + totals.payable;
  let x = 0;
  return (
    <>
      <p className="comm-owed">
        <span className="comm-owed-value">{formatPaise(owed)}</span>
        <span className="comm-owed-label">owed to agents, not yet paid</span>
      </p>
      <svg className="comm-bar" height="10" aria-hidden="true">
        {parts.map((p) => {
          const width = (p.amount / total) * 100;
          const at = x;
          x += width;
          return width > 0 ? (
            <rect
              key={p.key}
              className={`comm-${p.key}`}
              x={`${at}%`}
              width={`${width}%`}
              height="10"
            />
          ) : null;
        })}
      </svg>
      <ul className="comm-legend">
        {parts.map((p) => (
          <li key={p.key}>
            <Link className="comm-row" to={to(`commissions?status=${p.status}`)}>
              <span className={`dot comm-dot-${p.key}`} aria-hidden="true" />
              <span className="comm-label">{p.label}</span>
              <span className="comm-amount">{formatPaise(p.amount)}</span>
            </Link>
          </li>
        ))}
      </ul>
    </>
  );
}
