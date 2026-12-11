import { useState } from 'react';
import { api } from '../../api/client';
import { unwrap } from '../../api/problem';
import type { Customer, CustomerDocument } from '../../api/types';
import { useCustomerStages } from '../../app/data';
import { useOrg } from '../../app/org';
import { ActionDialog, NoteDialog, SelectField, TextField, type Errors } from '../../components';
import { count, formatPaise, parseRupees, rupeesInput } from '../../lib/format';
import { PlanFields } from './PlanFields';
import { checkPlan, defaultPlan, planBody, type PlanRow } from './plan';

interface Props {
  customer: Customer;
  onClose: () => void;
}

// The server's limits (`admin.rs`, check_price).
const MIN_TOTAL = 1000;
const MAX_TOTAL = 10_000_000_000;

function checkPrice(total: string, subsidy: string): Errors {
  const paise = parseRupees(total);
  const off = parseRupees(subsidy);
  const validTotal = paise !== undefined && paise >= MIN_TOTAL && paise <= MAX_TOTAL;
  return {
    total: validTotal ? undefined : 'Enter ₹10 up to ₹10 crore.',
    subsidy:
      off === undefined
        ? 'Enter an amount, or 0.'
        : validTotal && off > paise
          ? "It can't be more than the price."
          : undefined,
  };
}

function PriceFields({
  total,
  subsidy,
  setTotal,
  setSubsidy,
  errors,
  subsidyHelp,
}: {
  total: string;
  subsidy: string;
  setTotal: (value: string) => void;
  setSubsidy: (value: string) => void;
  errors: Errors;
  subsidyHelp?: string;
}) {
  const paise = parseRupees(total);
  return (
    <>
      <TextField
        label="System price, ₹"
        numeric
        autoFocus
        value={total}
        error={errors.total}
        help={paise === undefined ? 'The full price, before subsidy.' : formatPaise(paise)}
        onChange={(e) => setTotal(e.target.value)}
      />
      <TextField
        label="Subsidy, ₹"
        numeric
        value={subsidy}
        error={errors.subsidy}
        help={subsidyHelp}
        onChange={(e) => setSubsidy(e.target.value)}
      />
    </>
  );
}

// A valid price in paise, or undefined while it's being typed.
function validTotal(total: string): number | undefined {
  const paise = parseRupees(total);
  return paise !== undefined && paise >= MIN_TOTAL && paise <= MAX_TOTAL ? paise : undefined;
}

/*
  The plan follows the price until the admin edits it: typing a price
  fills 30/60/10 of it, as most projects are
*/
function usePlan(initial: PlanRow[]) {
  const [rows, setRows] = useState(initial);
  const [touched, setTouched] = useState(false);
  return {
    rows,
    setRows: (next: PlanRow[]) => {
      setTouched(true);
      setRows(next);
    },
    follow: (total: string) => {
      const paise = validTotal(total);
      if (!touched && paise !== undefined) setRows(defaultPlan(paise));
    },
  };
}

export function VerifyDialog({ customer: c, onClose }: Props) {
  const { orgId } = useOrg();
  const [total, setTotal] = useState('');
  const [subsidy, setSubsidy] = useState(rupeesInput(c.suggested_subsidy));
  const plan = usePlan([]);
  return (
    <ActionDialog
      title={`Verify ${c.name}`}
      body="All documents become verified and the install starts. The customer is asked for the advance, due in 7 days."
      confirm="Verify"
      done="Verified."
      onClose={onClose}
      validate={() => ({
        ...checkPrice(total, subsidy),
        ...(plan.rows.length === 0
          ? { instalments: 'Enter the price to fill the plan.' }
          : checkPlan(validTotal(total), plan.rows)),
      })}
      run={() =>
        unwrap(
          api.POST('/orgs/{org_id}/customers/{customer_id}/verify', {
            params: { path: { org_id: orgId, customer_id: c.id } },
            body: {
              total: parseRupees(total)!,
              subsidy: parseRupees(subsidy)!,
              plan: planBody(plan.rows),
            },
          }),
        )
      }
    >
      {(errors) => (
        <>
          <PriceFields
            {...{ total, subsidy, setSubsidy, errors }}
            setTotal={(value) => {
              setTotal(value);
              plan.follow(value);
            }}
            subsidyHelp={
              c.subsidy_requested
                ? 'Filled from the PM Surya Ghar table. Change it if needed.'
                : "They didn't ask for a subsidy."
            }
          />
          <PlanFields
            total={validTotal(total)}
            rows={plan.rows}
            setRows={plan.setRows}
            errors={errors}
          />
        </>
      )}
    </ActionDialog>
  );
}

export function PlanDialog({ customer: c, onClose }: Props) {
  const { orgId } = useOrg();
  const [total, setTotal] = useState(rupeesInput(c.price?.total ?? 0));
  const [subsidy, setSubsidy] = useState(rupeesInput(c.price?.subsidy ?? 0));
  const [rows, setRows] = useState<PlanRow[]>(() =>
    c.payments.map((p) => ({
      id: p.id,
      label: p.label,
      detail: p.detail ?? '',
      amount: rupeesInput(p.amount),
      locked: p.status === 'paid' || p.status === 'claimed',
    })),
  );
  const claimed = c.payments.find((p) => p.status === 'claimed');
  return (
    <ActionDialog
      title="Edit payment plan"
      confirm="Save plan"
      done="Payment plan saved."
      onClose={onClose}
      body={
        <>
          <p>The customer sees the new plan in the app, and is told of any amount now due.</p>
          {claimed && (
            <p className="warn">
              The customer says they paid {formatPaise(claimed.amount)}, so that instalment stays.
              If the money came, confirm it on the Payments page.
            </p>
          )}
        </>
      }
      validate={() => ({
        ...checkPrice(total, subsidy),
        ...checkPlan(validTotal(total), rows),
      })}
      run={() =>
        unwrap(
          api.PUT('/orgs/{org_id}/admin/customers/{customer_id}/plan', {
            params: { path: { org_id: orgId, customer_id: c.id } },
            body: {
              total: parseRupees(total)!,
              subsidy: parseRupees(subsidy)!,
              instalments: planBody(rows),
            },
          }),
        )
      }
    >
      {(errors) => (
        <>
          <PriceFields {...{ total, subsidy, setTotal, setSubsidy, errors }} />
          <PlanFields total={validTotal(total)} rows={rows} setRows={setRows} errors={errors} />
        </>
      )}
    </ActionDialog>
  );
}

export function StageDialog({ customer: c, onClose }: Props) {
  const { orgId } = useOrg();
  // The project's own stages, not the company's current list (F19).
  const own = useCustomerStages(orgId, c.id);
  const current = c.stage?.index ?? 1;
  const [stage, setStage] = useState(String(current));
  return (
    <ActionDialog
      title="Move stage"
      body="For a step that needed no installer, or a correction. The customer sees it in the app."
      confirm="Move"
      done="Stage moved."
      onClose={onClose}
      validate={() => ({
        stage_index: Number(stage) === current ? 'Choose another stage.' : undefined,
      })}
      run={() =>
        unwrap(
          api.PUT('/orgs/{org_id}/admin/customers/{customer_id}/stage', {
            params: { path: { org_id: orgId, customer_id: c.id } },
            body: { stage_index: Number(stage) },
          }),
        )
      }
    >
      {(errors) => (
        <SelectField
          label="Stage"
          value={stage}
          error={errors.stage_index}
          onChange={(e) => setStage(e.target.value)}
        >
          {own.data?.map(({ name }, i) => (
            <option key={i} value={i + 1}>
              {i + 1}. {name}
              {i + 1 === current ? ' (now)' : ''}
            </option>
          ))}
        </SelectField>
      )}
    </ActionDialog>
  );
}

export function HandoverDialog({ customer: c, onClose }: Props) {
  const { orgId } = useOrg();
  const unpaid = c.payments.filter((p) => p.status !== 'paid').length;
  return (
    <ActionDialog
      title={`Hand over to ${c.name}?`}
      confirm="Hand over"
      done="Handed over."
      onClose={onClose}
      body={
        <>
          <p>The install is finished as of today. This can&rsquo;t be undone.</p>
          {unpaid > 0 && (
            <p className="warn">
              {count(unpaid, 'payment')} {unpaid === 1 ? "isn't" : "aren't"} paid yet.
            </p>
          )}
        </>
      }
      run={() =>
        unwrap(
          api.POST('/orgs/{org_id}/customers/{customer_id}/handover', {
            params: { path: { org_id: orgId, customer_id: c.id } },
          }),
        )
      }
    />
  );
}

export function RejectDialog({ customer: c, onClose }: Props) {
  const { orgId } = useOrg();
  return (
    <NoteDialog
      title={`Don't take up ${c.name}?`}
      body="The registration closes and can't be reopened."
      label="Reason"
      help="The agent and the customer see this."
      danger
      confirm="Don't take up"
      done="Not taken up."
      onClose={onClose}
      send={(note) =>
        unwrap(
          api.POST('/orgs/{org_id}/customers/{customer_id}/reject', {
            params: { path: { org_id: orgId, customer_id: c.id } },
            body: { note },
          }),
        )
      }
    />
  );
}

export function ReturnDocumentDialog({
  customer: c,
  document,
  onClose,
}: Props & { document: CustomerDocument }) {
  const { orgId } = useOrg();
  return (
    <NoteDialog
      title={`Send ${document.title} back`}
      label="What's wrong"
      help={
        c.agent_name
          ? 'The agent can see this note and upload a replacement.'
          : 'Your office team can see this note and upload a replacement.'
      }
      confirm="Send back"
      done={c.agent_name ? 'Sent back to the agent.' : 'Document marked for replacement.'}
      onClose={onClose}
      send={(note) =>
        unwrap(
          api.POST('/orgs/{org_id}/customers/{customer_id}/documents/{kind}/return', {
            params: { path: { org_id: orgId, customer_id: c.id, kind: document.kind } },
            body: { note },
          }),
        )
      }
    />
  );
}
