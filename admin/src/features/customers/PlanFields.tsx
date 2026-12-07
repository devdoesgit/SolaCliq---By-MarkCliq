import type { Errors } from '../../components';
import { Button, TextField } from '../../components';
import { formatPaise, rupeesInput } from '../../lib/format';
import { MOST_INSTALMENTS, SPLITS, leftToPlace, split, type PlanRow } from './plan';

export function PlanFields({
  total,
  rows,
  setRows,
  errors,
}: {
  /** The price, paise; undefined while it isn't a valid amount. */
  total: number | undefined;
  rows: PlanRow[];
  setRows: (rows: PlanRow[]) => void;
  errors: Errors;
}) {
  const anyLocked = rows.some((r) => r.locked);
  const left = leftToPlace(total, rows);
  const change = (i: number, patch: Partial<PlanRow>) =>
    setRows(rows.map((row, j) => (j === i ? { ...row, ...patch } : row)));

  return (
    <fieldset className="plan">
      <legend className="t-label">Payment plan</legend>
      <p className="cell-sub">
        The first instalment is the advance, asked for now. The customer sees this plan in the app.
      </p>
      {!anyLocked && total !== undefined && (
        <div className="actions-row plan-fills" aria-label="Quick fill">
          {SPLITS.map((s) => (
            <Button
              key={s.name}
              compact
              onClick={() => {
                const amounts = split(
                  total,
                  s.parts.map((p) => p[2]),
                );
                setRows(
                  s.parts.map(([label, detail], i) => ({
                    label,
                    detail,
                    amount: rupeesInput(amounts[i]),
                    locked: false,
                  })),
                );
              }}
            >
              {s.name}
            </Button>
          ))}
        </div>
      )}
      <ol className="plan-rows">
        {rows.map((row, i) => (
          <li key={row.id ?? `new-${i}`} className="plan-row">
            <div className="plan-name">
              <TextField
                label={i === 0 ? 'Name (advance)' : 'Name'}
                value={row.label}
                disabled={row.locked}
                error={errors[`instalments[${i}].label`]}
                onChange={(e) => change(i, { label: e.target.value })}
              />
            </div>
            <div className="plan-when">
              <TextField
                label="When"
                value={row.detail}
                disabled={row.locked}
                error={errors[`instalments[${i}].detail`]}
                onChange={(e) => change(i, { detail: e.target.value })}
              />
            </div>
            <div className="plan-amount">
              <TextField
                label="Amount, ₹"
                numeric
                value={row.amount}
                disabled={row.locked}
                error={errors[`instalments[${i}].amount`]}
                help={row.locked ? 'Paid or claimed, so it stays.' : undefined}
                onChange={(e) => change(i, { amount: e.target.value })}
              />
            </div>
            {!row.locked && rows.length > 1 && (
              <Button
                compact
                variant="ghost"
                className="plan-remove"
                aria-label={`Remove instalment ${i + 1}`}
                onClick={() => setRows(rows.filter((_, j) => j !== i))}
              >
                Remove
              </Button>
            )}
          </li>
        ))}
      </ol>
      <div className="plan-foot">
        {rows.length < MOST_INSTALMENTS && (
          <Button
            compact
            onClick={() =>
              setRows([
                ...rows,
                {
                  label: '',
                  detail: '',
                  amount: left !== undefined && left > 0 ? rupeesInput(left) : '',
                  locked: false,
                },
              ])
            }
          >
            Add instalment
          </Button>
        )}
        <span
          className={
            errors.instalments ? 'plan-left t-body-sm sc-field-error' : 'plan-left cell-sub'
          }
          role={errors.instalments ? 'alert' : undefined}
        >
          {errors.instalments ??
            (left === undefined
              ? ''
              : left === 0
                ? 'Adds up to the price.'
                : left > 0
                  ? `${formatPaise(left)} left to place.`
                  : `${formatPaise(-left)} over the price.`)}
        </span>
      </div>
    </fieldset>
  );
}
