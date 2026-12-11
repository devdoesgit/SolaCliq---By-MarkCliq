import { useQueryClient } from '@tanstack/react-query';
import { useRef, useState, type FormEvent } from 'react';
import { Link, useNavigate, useParams } from 'react-router';
import { api } from '../../api/client';
import { ApiProblem, unwrap } from '../../api/problem';
import type { components } from '../../api/schema';
import { useAnnounce } from '../../app/announce';
import { useOrg } from '../../app/org';
import {
  Button,
  Notice,
  PageHeader,
  QueryState,
  Section,
  SelectField,
  TextField,
} from '../../components';
import { CONNECTION, INDIAN_STATES, ROOF } from '../../lib/labels';
import { useLead } from '../leads/queries';
import { KycFilePicker } from './KycFilePicker';
import { uploadKycFiles, type Kind, type KycSelection } from './kycUpload';

type Lead = components['schemas']['Lead'];
type Request = components['schemas']['CustomerRegistrationCreate'];

const documents = [
  ['aadhaar', 'Aadhaar', true],
  ['pan', 'PAN', true],
  ['electricity_bill', 'Electricity bill', true],
  ['land_document', 'Land document', true],
  ['signature', 'Signature', true],
  ['bank_proof', 'Bank proof', false],
  ['roof_photo', 'Roof photo', false],
  ['name_change', 'Name change document', false],
] as const satisfies ReadonlyArray<readonly [Kind, string, boolean]>;

export function NewCustomerPage() {
  const { orgId } = useOrg();
  return <RegistrationForm key={orgId} />;
}

export function ConvertLeadPage() {
  const { leadId = '' } = useParams();
  const { orgId, to } = useOrg();
  const lead = useLead(orgId, leadId);
  const back = { to: to(`leads/${leadId}`), label: 'Back to lead' };
  return (
    <QueryState query={lead}>
      {(item) =>
        item.customer_id || item.status !== 'won' ? (
          <>
            <PageHeader title="Convert lead to customer" back={back} />
            {item.customer_id ? (
              <Notice
                title="This lead already has a customer"
                action={
                  <Link
                    className="sc-btn sc-btn-secondary"
                    to={to(`customers/${item.customer_id}`)}
                  >
                    Open customer
                  </Link>
                }
              />
            ) : (
              <Notice
                title="Mark this lead won first"
                body="A won lead can be used to start a customer registration."
              />
            )}
          </>
        ) : (
          <RegistrationForm key={`${orgId}/${item.id}`} lead={item} />
        )
      }
    </QueryState>
  );
}

function RegistrationForm({ lead }: { lead?: Lead }) {
  const { orgId, to } = useOrg();
  const navigate = useNavigate();
  const client = useQueryClient();
  const announce = useAnnounce();
  const [files, setFiles] = useState<Partial<Record<Kind, KycSelection[]>>>({});
  const [state, setState] = useState('');
  const [subsidy, setSubsidy] = useState(false);
  const [sending, setSending] = useState(false);
  const [problem, setProblem] = useState<ApiProblem>();
  const [progress, setProgress] = useState('');
  const [missing, setMissing] = useState<Kind[]>([]);
  const running = useRef(false);
  const uploaded = useRef(new Map<File, string>());
  const sent = useRef<{ body: string; key: string }>(null);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (running.current) return;
    const selected = documents.filter(
      ([kind, , required]) =>
        (required || (kind === 'bank_proof' && subsidy)) && !files[kind]?.length,
    );
    setMissing(selected.map(([kind]) => kind));
    setProblem(undefined);
    if (selected.length) {
      document.getElementById('registration-documents')?.focus();
      return;
    }
    const data = new FormData(event.currentTarget);
    const field = (name: string) => String(data.get(name) ?? '').trim();
    const body: Request = {
      name: field('name'),
      phone: field('phone'),
      email: field('email'),
      address: field('address'),
      city: field('city'),
      pin_code: field('pin_code'),
      state: field('state'),
      discom: field('discom'),
      consumer_number: field('consumer_number'),
      sanctioned_load_kw: Number(field('sanctioned_load_kw')),
      proposed_kw: Number(field('proposed_kw')),
      connection_type: field('connection_type') as Request['connection_type'],
      roof: field('roof') as Request['roof'],
      subsidy,
      consent: data.has('consent'),
      documents: [],
      lead_id: lead?.id,
    };
    if (body.proposed_kw <= 0 || body.sanctioned_load_kw <= 0) {
      const fields: Record<string, string> = {};
      if (body.proposed_kw <= 0) fields.proposed_kw = 'Enter a capacity greater than zero.';
      if (body.sanctioned_load_kw <= 0)
        fields.sanctioned_load_kw = 'Enter a load greater than zero.';
      setProblem(
        new ApiProblem(
          422,
          'registration.capacity',
          'Check the connection and system sizes',
          fields,
        ),
      );
      return;
    }
    running.current = true;
    setSending(true);
    try {
      for (const [kind, label] of documents) {
        const chosen = files[kind];
        if (!chosen?.length) continue;
        setProgress(`Uploading ${label}…`);
        body.documents.push({ kind, files: await uploadKycFiles(orgId, chosen, uploaded.current) });
      }
      const json = JSON.stringify(body);
      if (sent.current?.body !== json) sent.current = { body: json, key: crypto.randomUUID() };
      setProgress('Submitting registration…');
      const customer = await unwrap(
        api.POST('/orgs/{org_id}/customer-registrations', {
          params: { path: { org_id: orgId }, header: { 'Idempotency-Key': sent.current.key } },
          body,
        }),
      );
      void client.invalidateQueries({ queryKey: ['org', orgId] });
      announce('Customer submitted for review.');
      void navigate(to(`customers/${customer.id}`), { replace: true });
    } catch (error) {
      const failure =
        error instanceof ApiProblem
          ? error
          : new ApiProblem(0, 'unknown', 'Could not submit the registration. Try again.');
      if (failure.fields.documents) uploaded.current.clear();
      if (lead && (failure.code === 'lead.already_converted' || failure.code === 'lead.not_won')) {
        void client.invalidateQueries({ queryKey: ['org', orgId, 'lead', lead.id] });
      }
      setProblem(failure);
      requestAnimationFrame(() => document.getElementById('registration-error')?.focus());
    } finally {
      setSending(false);
      running.current = false;
      setProgress('');
    }
  }

  const error = (field: string) => problem?.fields[field];
  const initialRoof = lead?.roof_type && Object.hasOwn(ROOF, lead.roof_type) ? lead.roof_type : '';
  return (
    <>
      <PageHeader
        title={lead ? 'Convert lead to customer' : 'Add customer'}
        meta={lead ? lead.name : undefined}
        back={
          lead
            ? { to: to(`leads/${lead.id}`), label: 'Back to lead' }
            : { to: to('customers'), label: 'Back to customers' }
        }
      />
      <form className="registration-form" onSubmit={(event) => void submit(event)}>
        {problem && (
          <div id="registration-error" tabIndex={-1}>
            <Notice
              tone="danger"
              announce
              title={problem.message}
              body={Object.values(problem.fields).join(' ') || undefined}
            />
          </div>
        )}
        <fieldset className="registration-fields" disabled={sending}>
          <div className="registration-details">
            <Section title="Customer and installation site">
              <div className="form-grid registration-address-grid">
                <TextField
                  label="Full name"
                  name="name"
                  defaultValue={lead?.name}
                  required
                  maxLength={100}
                  error={error('name')}
                />
                <TextField
                  label="Mobile number"
                  name="phone"
                  type="tel"
                  defaultValue={lead?.phone}
                  required
                  pattern="[6-9][0-9]{9}"
                  maxLength={10}
                  error={error('phone')}
                />
                <TextField
                  label="Email"
                  name="email"
                  type="email"
                  defaultValue={lead?.email}
                  required
                  maxLength={254}
                  error={error('email')}
                />
                <TextField
                  label="Site address"
                  name="address"
                  defaultValue={lead?.extra.Address ?? lead?.extra.address}
                  required
                  maxLength={200}
                  error={error('address')}
                />
                <TextField
                  label="City"
                  name="city"
                  defaultValue={lead?.city}
                  required
                  maxLength={80}
                  error={error('city')}
                />
                <TextField
                  label="PIN code"
                  name="pin_code"
                  defaultValue={lead?.pin_code}
                  required
                  inputMode="numeric"
                  pattern="[1-9][0-9]{5}"
                  maxLength={6}
                  error={error('pin_code')}
                />
                <SelectField
                  label="State"
                  name="state"
                  required
                  value={state}
                  displayValue={state || 'Choose state'}
                  onChange={(event) => setState(event.target.value)}
                  error={error('state')}
                >
                  <option value="" disabled>
                    Choose state
                  </option>
                  {INDIAN_STATES.map((state) => (
                    <option key={state} value={state}>
                      {state}
                    </option>
                  ))}
                </SelectField>
              </div>
            </Section>
            <Section title="Electricity connection and system">
              <div className="form-grid">
                <TextField
                  label="DISCOM"
                  name="discom"
                  required
                  maxLength={80}
                  error={error('discom')}
                />
                <TextField
                  label="Consumer number"
                  name="consumer_number"
                  required
                  maxLength={30}
                  error={error('consumer_number')}
                />
                <TextField
                  label="Sanctioned load (kW)"
                  name="sanctioned_load_kw"
                  type="number"
                  min="0"
                  max="1000"
                  step="any"
                  required
                  error={error('sanctioned_load_kw')}
                />
                <TextField
                  label="Proposed system (kW)"
                  name="proposed_kw"
                  type="number"
                  min="0"
                  max="1000"
                  step="any"
                  required
                  error={error('proposed_kw')}
                />
                <SelectField
                  label="Connection type"
                  name="connection_type"
                  required
                  defaultValue=""
                  error={error('connection_type')}
                >
                  <option value="">Choose type</option>
                  {Object.entries(CONNECTION).map(([value, label]) => (
                    <option key={value} value={value}>
                      {label}
                    </option>
                  ))}
                </SelectField>
                <SelectField
                  label="Roof type"
                  name="roof"
                  required
                  defaultValue={initialRoof}
                  error={error('roof')}
                >
                  <option value="">Choose roof</option>
                  {Object.entries(ROOF).map(([value, label]) => (
                    <option key={value} value={value}>
                      {label}
                    </option>
                  ))}
                </SelectField>
              </div>
              <label className="registration-check">
                <input
                  type="checkbox"
                  checked={subsidy}
                  onChange={(event) => setSubsidy(event.target.checked)}
                />
                Customer is applying for PM Surya Ghar subsidy
              </label>
            </Section>
          </div>
          <div id="registration-documents" tabIndex={-1}>
            <Section title="KYC documents" aside="JPEG, PNG or PDF · 50 MB per file">
              {missing.length > 0 && (
                <Notice tone="warning" announce title="Add the required documents to continue" />
              )}
              <div className="registration-documents">
                {documents.map(([kind, label, required]) => (
                  <KycFilePicker
                    key={kind}
                    label={label}
                    aadhaar={kind === 'aadhaar'}
                    required={required || (kind === 'bank_proof' && subsidy)}
                    files={files[kind] ?? []}
                    error={missing.includes(kind) ? 'Add at least one file.' : undefined}
                    onChange={(selected) => {
                      setFiles((previous) => ({ ...previous, [kind]: selected }));
                      if (selected.length)
                        setMissing((previous) => previous.filter((item) => item !== kind));
                    }}
                  />
                ))}
              </div>
            </Section>
          </div>
          <Section title="Customer consent">
            <label className="registration-check">
              <input type="checkbox" name="consent" required />
              The customer agreed to share these details and documents with our company for their
              installation and any subsidy claim.
            </label>
            <p className="muted">
              Submitting sends the customer an account setup email and puts the registration in KYC
              review.
            </p>
          </Section>
        </fieldset>
        <div className="actions-row registration-submit">
          <Button type="submit" variant="primary" disabled={sending}>
            Submit for review
          </Button>
          {progress && <span role="status">{progress}</span>}
        </div>
      </form>
    </>
  );
}
