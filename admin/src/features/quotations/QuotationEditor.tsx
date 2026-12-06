import { useState, type FormEvent } from 'react';
import { useQueryClient } from '@tanstack/react-query';
import { api } from '../../api/client';
import { unwrap } from '../../api/problem';
import {
  ActionDialog,
  Button,
  DialogButton,
  Icon,
  Notice,
  Section,
  SelectField,
  TextArea,
  TextField,
} from '../../components';
import { formatPaise, indiaDay, parseRupees, rupeesInput } from '../../lib/format';
import { errorMessage, packagePath, usePackages, type Draft, type Offer } from './data';
import './quotations.css';

function editable(offer: Offer) {
  return offer.items.map((item) => ({
    key: crypto.randomUUID(),
    description: item.description,
    quantity: String(item.quantity),
    price: rupeesInput(item.unit_price),
  }));
}
export function QuotationEditor({
  orgId,
  initial,
  save,
}: {
  orgId: string;
  initial: Draft;
  save: (draft: Draft) => Promise<void>;
}) {
  const packages = usePackages(orgId);
  const client = useQueryClient();
  const [recipient, setRecipient] = useState(initial.recipient);
  const [valid, setValid] = useState(initial.valid_until);
  const [lines, setLines] = useState(() => editable(initial.offer));
  const [subsidy, setSubsidy] = useState(rupeesInput(initial.offer.subsidy));
  const [terms, setTerms] = useState(initial.offer.terms);
  const [packageId, setPackageId] = useState('');
  const [packageName, setPackageName] = useState('');
  const [packageVersion, setPackageVersion] = useState(0);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');
  const total = lines.reduce(
    (sum, row) => sum + (parseRupees(row.price) ?? 0) * Number(row.quantity),
    0,
  );
  const estimated = parseRupees(subsidy) ?? 0;

  function changeLine(key: string, field: 'description' | 'quantity' | 'price', value: string) {
    setLines((rows) => rows.map((row) => (row.key === key ? { ...row, [field]: value } : row)));
  }
  function applyPackage(id: string) {
    const pack = packages.data?.find((item) => item.id === id);
    setPackageId(id);
    setPackageName(pack?.name ?? '');
    setPackageVersion(pack?.version ?? 0);
    if (pack) {
      setLines(editable(pack.offer));
      setSubsidy(rupeesInput(pack.offer.subsidy));
      setTerms(pack.offer.terms);
    }
  }
  function readOffer(): Offer {
    const items = lines.map((row) => {
      const quantity = Number(row.quantity),
        price = parseRupees(row.price);
      if (
        !row.description.trim() ||
        !Number.isInteger(quantity) ||
        quantity < 1 ||
        price === undefined
      )
        throw new Error('Enter a description, whole quantity and unit price for each item.');
      return { description: row.description.trim(), quantity, unit_price: price };
    });
    if (parseRupees(subsidy) === undefined || estimated > total)
      throw new Error('Enter a subsidy between zero and the installer price.');
    return { items, subsidy: estimated, terms };
  }
  async function run(action: () => Promise<void>) {
    if (busy) return;
    setBusy(true);
    setError('');
    setMessage('');
    try {
      await action();
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setBusy(false);
    }
  }
  function submit(e: FormEvent) {
    e.preventDefault();
    void run(() => save({ recipient, valid_until: valid, offer: readOffer() }));
  }

  async function storePackage(update: boolean) {
    if (!packageName.trim()) throw new Error('Enter a package name.');
    const id = update ? packageId : crypto.randomUUID();
    const result = await unwrap(
      api.PUT(packagePath, {
        params: { path: { org_id: orgId, package_id: id } },
        body: {
          name: packageName.trim(),
          offer: readOffer(),
          version: update ? packageVersion : 0,
        },
      }),
    );
    await packages.refetch();
    setPackageId(result.id);
    setPackageVersion(result.version);
    setMessage('Package saved.');
  }
  async function removePackage() {
    await unwrap(
      api.DELETE(packagePath, { params: { path: { org_id: orgId, package_id: packageId } } }),
    );
    setPackageId('');
    setPackageName('');
    setPackageVersion(0);
    await client.invalidateQueries({ queryKey: ['org', orgId, 'quote-packages'] });
  }
  return (
    <>
      <form onSubmit={submit} className="quote-form">
        <fieldset disabled={busy}>
          <Section title="Recipient">
            <div className="quote-fields">
              {(['name', 'phone', 'email', 'location'] as const).map((field, index) => (
                <TextField
                  key={field}
                  label={['Recipient name', 'Phone', 'Email', 'Location'][index]}
                  type={field === 'email' ? 'email' : field === 'phone' ? 'tel' : 'text'}
                  required={field === 'name'}
                  maxLength={[160, 40, 254, 300][index]}
                  value={recipient[field]}
                  onChange={(e) => setRecipient({ ...recipient, [field]: e.target.value })}
                />
              ))}
              <TextField
                label="Valid until"
                type="date"
                required
                min={indiaDay()}
                max={indiaDay(365)}
                value={valid}
                onChange={(e) => setValid(e.target.value)}
              />
            </div>
          </Section>
          <Section title="Equipment and installation">
            {!!packages.data?.length && (
              <SelectField
                label="Use a saved package"
                value={packageId}
                onChange={(e) => applyPackage(e.target.value)}
              >
                <option value="">Custom quote</option>
                {packages.data.map((p) => (
                  <option key={p.id} value={p.id}>
                    {p.name}
                  </option>
                ))}
              </SelectField>
            )}
            {packages.error && (
              <p role="alert">
                Packages could not be loaded.{' '}
                <Button compact onClick={() => void packages.refetch()}>
                  Retry
                </Button>
              </p>
            )}
            {lines.map((row, index) => (
              <div className="quote-line" key={row.key}>
                <TextField
                  label={'Item ' + (index + 1)}
                  required
                  maxLength={300}
                  value={row.description}
                  onChange={(e) => changeLine(row.key, 'description', e.target.value)}
                />
                <TextField
                  label="Quantity"
                  required
                  type="number"
                  min={1}
                  max={100000}
                  value={row.quantity}
                  onChange={(e) => changeLine(row.key, 'quantity', e.target.value)}
                />
                <TextField
                  label="Unit price, ₹"
                  required
                  numeric
                  value={row.price}
                  onChange={(e) => changeLine(row.key, 'price', e.target.value)}
                />
                <Button
                  compact
                  disabled={lines.length === 1}
                  aria-label={'Remove item ' + (index + 1)}
                  onClick={() => setLines(lines.filter((l) => l.key !== row.key))}
                >
                  Remove
                </Button>
              </div>
            ))}
            <Button
              compact
              disabled={lines.length >= 60}
              onClick={() =>
                setLines([
                  ...lines,
                  ...editable({
                    items: [{ description: '', unit_price: 0, quantity: 1 }],
                    subsidy: 0,
                    terms: '',
                  }),
                ])
              }
            >
              Add item
            </Button>
          </Section>
          <Section title="Pricing and terms">
            <TextField
              label="Estimated subsidy, ₹"
              required
              numeric
              value={subsidy}
              onChange={(e) => setSubsidy(e.target.value)}
            />
            <TextArea
              label="Scope, warranty and payment terms"
              maxLength={4000}
              value={terms}
              onChange={(e) => setTerms(e.target.value)}
            />
            <dl className="quote-totals">
              <dt>Total, GST included</dt>
              <dd>{Number.isSafeInteger(total) ? formatPaise(total) : '—'}</dd>
              <dt>Estimated cost to the customer after subsidy</dt>
              <dd>
                {Number.isSafeInteger(total - estimated) ? formatPaise(total - estimated) : '—'}
              </dd>
            </dl>
          </Section>
          {error && <Notice tone="danger" announce title={error} />}
          {message && <p role="status">{message}</p>}
          <div>
            <Button type="submit" variant="primary">
              {busy ? 'Saving…' : 'Save draft'}
            </Button>
          </div>
        </fieldset>
      </form>
      {/* Outside the form: its dialog has a form of its own. */}
      <details className="card quote-package">
        <summary>
          <span>Save equipment and terms as a package</span>
          <Icon name="chevron" size={16} />
        </summary>
        <div className="quote-package-body">
          <TextField
            label="Package name"
            maxLength={100}
            value={packageName}
            onChange={(e) => setPackageName(e.target.value)}
          />
          <div className="actions">
            <Button compact disabled={busy} onClick={() => void run(() => storePackage(false))}>
              Save new package
            </Button>
            {packageId && (
              <>
                <Button compact disabled={busy} onClick={() => void run(() => storePackage(true))}>
                  Update selected package
                </Button>
                <DialogButton
                  label="Remove package"
                  variant="danger"
                  compact
                  disabled={busy}
                  dialog={(close) => (
                    <ActionDialog
                      title={`Remove ${packageName || 'this package'}?`}
                      body="It's taken out of the company's saved packages. Quotations that used it keep their items."
                      confirm="Remove package"
                      danger
                      done="Package removed."
                      onClose={close}
                      run={removePackage}
                    />
                  )}
                />
              </>
            )}
          </div>
        </div>
      </details>
    </>
  );
}
