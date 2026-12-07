import type { Errors } from '../../components';
import { formatPaise, parseRupees, rupeesInput } from '../../lib/format';

/*
  A project's payment plan, as the admin edits it (F26)
  ----------------------------------------------------------------------
  - 1 to 6 instalments adding up to the price; the first is the advance
  - paid and claimed ones are shown but locked: the server refuses a change
  - quick fills split the price; the last part takes what rounding leaves
*/

export const MOST_INSTALMENTS = 6;

export interface PlanRow {
  /** On the project already; none for a new one. */
  id?: string;
  label: string;
  detail: string;
  /** Rupees, as typed. */
  amount: string;
  locked: boolean;
}

export const SPLITS: { name: string; parts: [string, string, number][] }[] = [
  {
    name: '30 / 60 / 10',
    parts: [
      ['Advance', 'Before the survey', 30],
      ['On installation', 'After panels are fixed', 60],
      ['On handover', 'After net meter', 10],
    ],
  },
  {
    name: '50 / 50',
    parts: [
      ['Advance', 'Before the survey', 50],
      ['On handover', 'After net meter', 50],
    ],
  },
  { name: '100%', parts: [['Full payment', 'Before the survey', 100]] },
];

/** Splits `total` paise by percentages in whole rupees; the last takes the rest. */
export function split(total: number, shares: number[]): number[] {
  const parts = shares.map((s) => Math.floor((total * s) / 100 / 100) * 100);
  parts[parts.length - 1] = total - parts.slice(0, -1).reduce((a, b) => a + b, 0);
  return parts;
}

export function defaultPlan(total: number): PlanRow[] {
  const [first] = SPLITS;
  const amounts = split(
    total,
    first.parts.map((p) => p[2]),
  );
  return first.parts.map(([label, detail], i) => ({
    label,
    detail,
    amount: rupeesInput(amounts[i]),
    locked: false,
  }));
}

/** What the plan still has to place: price minus the instalments. */
export function leftToPlace(total: number | undefined, rows: PlanRow[]): number | undefined {
  if (total === undefined) return undefined;
  let sum = 0;
  for (const row of rows) {
    const paise = parseRupees(row.amount);
    if (paise === undefined) return undefined;
    sum += paise;
  }
  return total - sum;
}

/** The same checks as the server (`plan.rs`), by the API's field names. */
export function checkPlan(total: number | undefined, rows: PlanRow[]): Errors {
  const errors: Errors = {};
  rows.forEach((row, i) => {
    const label = row.label.trim();
    if (!label || label.length > 60) errors[`instalments[${i}].label`] = 'Give it a name.';
    if (row.detail.trim().length > 80) errors[`instalments[${i}].detail`] = 'Up to 80 characters.';
    const paise = parseRupees(row.amount);
    if (paise === undefined || paise < 100) errors[`instalments[${i}].amount`] = '₹1 or more.';
  });
  const left = leftToPlace(total, rows);
  if (total !== undefined && left !== undefined && left !== 0) {
    errors.instalments =
      left > 0
        ? `${formatPaise(left)} of the price isn't in an instalment yet.`
        : `The instalments are ${formatPaise(-left)} more than the price.`;
  }
  return errors;
}

/** The plan as the API takes it. */
export function planBody(rows: PlanRow[]) {
  return rows.map((row) => ({
    ...(row.id ? { id: row.id } : {}),
    label: row.label.trim(),
    ...(row.detail.trim() ? { detail: row.detail.trim() } : {}),
    amount: parseRupees(row.amount)!,
  }));
}
