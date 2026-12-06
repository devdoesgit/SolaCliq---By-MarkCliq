import { useState } from 'react';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { Link, useNavigate, useParams, useSearchParams } from 'react-router';
import { api } from '../../api/client';
import { unwrap } from '../../api/problem';
import { useOrg } from '../../app/org';
import { usePages } from '../../app/data';
import {
  ActionDialog,
  Button,
  DialogButton,
  Facts,
  Notice,
  PageHeader,
  PagedTable,
  QueryState,
  Section,
} from '../../components';
import { formatDay, formatPaise, indiaDay } from '../../lib/format';
import { errorMessage, quotePath, quotesPath, type Draft, type Quote } from './data';
import { QuotationEditor } from './QuotationEditor';

export function QuoteList({ leadId }: { leadId?: string }) {
  const { orgId, to } = useOrg();
  const query = usePages(orgId, ['quotations', leadId ?? ''], (cursor, signal) =>
    unwrap(
      api.GET(quotesPath, {
        params: { path: { org_id: orgId }, query: { lead_id: leadId, cursor } },
        signal,
      }),
    ),
  );
  return (
    <Section
      title={leadId ? 'Quotes' : 'Company quotes'}
      actions={
        <Link
          className="sc-btn sc-btn-primary sc-btn-compact"
          to={to('quotes/new' + (leadId ? '?lead=' + encodeURIComponent(leadId) : ''))}
        >
          {leadId ? 'Create quote' : 'New quote'}
        </Link>
      }
    >
      <PagedTable
        caption="Quotations"
        query={query}
        rowKey={(r) => r.id}
        empty={leadId ? 'No quotes for this lead yet.' : 'No quotes yet.'}
        columns={[
          {
            label: 'Quote',
            render: (r) => (
              <Link to={to('quotes/' + r.id)}>
                {r.reference} · R{r.revision}
              </Link>
            ),
          },
          ...(!leadId
            ? [{ label: 'Recipient', render: (r: { recipient: string }) => r.recipient }]
            : []),
          { label: 'Price', render: (r) => formatPaise(r.total) },
          { label: 'Status', render: (r) => (r.issued ? 'Issued' : 'Draft') },
        ]}
      />
    </Section>
  );
}
export function QuotesPage() {
  return (
    <>
      <PageHeader title="Quotes" />
      <QuoteList />
    </>
  );
}

const blankRecipient = { name: '', phone: '', email: '', location: '' };
const blankOffer = {
  items: [{ description: '', quantity: 1, unit_price: 0 }],
  subsidy: 0,
  terms: '',
};
export function NewQuotePage() {
  const { orgId, to } = useOrg();
  const [params] = useSearchParams();
  const leadId = params.get('lead');
  const navigate = useNavigate();
  const client = useQueryClient();
  const [key] = useState(() => crypto.randomUUID());
  const lead = useQuery({
    queryKey: ['org', orgId, 'lead', leadId],
    enabled: !!leadId,
    queryFn: ({ signal }) =>
      unwrap(
        api.GET('/orgs/{org_id}/leads/{lead_id}', {
          params: { path: { org_id: orgId, lead_id: leadId! } },
          signal,
        }),
      ),
  });
  async function save(draft: Draft) {
    const result = await unwrap(
      api.POST(quotesPath, {
        params: { path: { org_id: orgId }, header: { 'Idempotency-Key': key } },
        body: { ...draft, lead_id: leadId ?? undefined },
      }),
    );
    client.setQueryData(['org', orgId, 'quotation', result.id], result);
    void client.invalidateQueries({ queryKey: ['org', orgId, 'quotations'] });
    void navigate(to('quotes/' + result.id), { replace: true });
  }
  const editor = (recipient: Draft['recipient']) => (
    <QuotationEditor
      key={leadId ?? 'walk-in'}
      orgId={orgId}
      initial={{ recipient, offer: blankOffer, valid_until: indiaDay(30) }}
      save={save}
    />
  );
  return (
    <>
      <PageHeader
        title="New quote"
        back={{
          to: leadId ? to('leads/' + leadId) : to('quotes'),
          label: leadId ? 'Back to lead' : 'All quotes',
        }}
      />
      {leadId ? (
        <QueryState query={lead}>
          {(l) =>
            editor({
              name: l.name,
              phone: l.phone,
              email: l.email ?? '',
              location: [l.city, l.pin_code].filter(Boolean).join(', '),
            })
          }
        </QueryState>
      ) : (
        editor(blankRecipient)
      )}
    </>
  );
}

export function QuotePage() {
  const { orgId } = useOrg();
  const { quoteId = '' } = useParams();
  const query = useQuery({
    queryKey: ['org', orgId, 'quotation', quoteId],
    queryFn: ({ signal }) =>
      unwrap(
        api.GET(quotePath, { params: { path: { org_id: orgId, quote_id: quoteId } }, signal }),
      ),
  });
  return <QueryState query={query}>{(q) => <QuoteRecord key={q.id} quote={q} />}</QueryState>;
}
function QuoteRecord({ quote }: { quote: Quote }) {
  const { orgId, to } = useOrg();
  const navigate = useNavigate();
  const client = useQueryClient();
  const [editing, setEditing] = useState<Quote['revisions'][number] | null>(null);
  const [selected, setSelected] = useState<number | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const revision = quote.revisions.find((r) => r.revision === selected) ?? quote.revisions[0];
  const current = quote.revisions[0].revision === revision.revision;
  const { draft } = revision;
  const recipient = draft.recipient;
  const params = { path: { org_id: orgId, quote_id: quote.id } };
  function sync(q: Quote) {
    client.setQueryData(['org', orgId, 'quotation', q.id], q);
    void client.invalidateQueries({ queryKey: ['org', orgId, 'quotations'] });
    setSelected(null);
  }
  async function run(fn: () => Promise<void>) {
    if (busy) return;
    setBusy(true);
    setError('');
    try {
      await fn();
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setBusy(false);
    }
  }
  async function change(action: 'issue' | 'revise') {
    const body = { revision: revision.revision, version: revision.version };
    const result =
      action === 'issue'
        ? await unwrap(
            api.POST('/orgs/{org_id}/admin/quotations/{quote_id}/issue', { params, body }),
          )
        : await unwrap(
            api.POST('/orgs/{org_id}/admin/quotations/{quote_id}/revise', { params, body }),
          );
    sync(result);
    if (action === 'revise') setEditing(result.revisions[0]);
  }
  async function download() {
    const blob = await unwrap(
      api.GET('/orgs/{org_id}/admin/quotations/{quote_id}/revisions/{revision}/pdf', {
        params: { path: { ...params.path, revision: revision.revision } },
        parseAs: 'blob',
      }),
    );
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = quote.reference + '-R' + revision.revision + '.pdf';
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  }
  async function remove() {
    await unwrap(api.DELETE(quotePath, { params }));
    client.removeQueries({ queryKey: ['org', orgId, 'quotation', quote.id] });
    void navigate(to('quotes'), { replace: true });
  }
  return (
    <>
      <PageHeader
        title={quote.reference}
        meta={'Revision ' + revision.revision + ' · ' + (revision.issued_at ? 'Issued' : 'Draft')}
        back={{ to: to('quotes'), label: 'All quotes' }}
      />
      {error && <Notice tone="danger" title={error} announce />}
      {editing ? (
        <>
          <QuotationEditor
            orgId={orgId}
            initial={editing.draft}
            save={async (d) => {
              const result = await unwrap(
                api.PUT(quotePath, {
                  params,
                  body: { revision: editing.revision, version: editing.version, draft: d },
                }),
              );
              sync(result);
              setEditing(null);
            }}
          />
          <Button onClick={() => setEditing(null)}>Cancel editing</Button>
        </>
      ) : (
        <>
          <div className="toolbar">
            <div className="actions">
              {current && !revision.issued_at && (
                <>
                  <Button disabled={busy} onClick={() => setEditing(revision)}>
                    Edit draft
                  </Button>
                  <Button
                    disabled={busy}
                    variant="primary"
                    onClick={() => void run(() => change('issue'))}
                  >
                    {busy ? 'Working…' : 'Issue quotation'}
                  </Button>
                </>
              )}
              {revision.issued_at && (
                <Button disabled={busy} variant="primary" onClick={() => void run(download)}>
                  Download PDF
                </Button>
              )}
              {current && revision.issued_at && (
                <Button disabled={busy} onClick={() => void run(() => change('revise'))}>
                  Create revision
                </Button>
              )}
            </div>
          </div>
          <div className="split">
            <div className="col">
              <Section title={recipient.name}>
                <Facts
                  items={[
                    ['Phone', recipient.phone],
                    ['Email', recipient.email],
                    ['Location', recipient.location],
                    ['Valid until', formatDay(draft.valid_until)],
                  ]}
                />
                {quote.lead_id && <Link to={to('leads/' + quote.lead_id)}>Open linked lead</Link>}
              </Section>
              <Section title="Equipment and installation">
                <table className="quote-items">
                  <thead>
                    <tr>
                      <th>Item</th>
                      <th>Qty</th>
                      <th>Unit price</th>
                      <th>Amount</th>
                    </tr>
                  </thead>
                  <tbody>
                    {draft.offer.items.map((item, i) => (
                      <tr key={i}>
                        <td>{item.description}</td>
                        <td>{item.quantity}</td>
                        <td>{formatPaise(item.unit_price)}</td>
                        <td>{formatPaise(item.quantity * item.unit_price)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </Section>
              {draft.offer.terms && (
                <Section title="Scope, warranty and payment terms">
                  <p className="quote-terms">{draft.offer.terms}</p>
                </Section>
              )}
            </div>
            <div className="col col-side">
              <Section title="Quotation total">
                <Facts
                  items={[
                    ['Total, GST included', formatPaise(revision.total)],
                    ['Estimated subsidy', formatPaise(draft.offer.subsidy)],
                    [
                      'Estimated cost to the customer after subsidy',
                      formatPaise(revision.total - draft.offer.subsidy),
                    ],
                  ]}
                />
              </Section>
              <Section title="Revisions">
                {quote.revisions.map((r) => (
                  <Button
                    key={r.revision}
                    disabled={busy || revision.revision === r.revision}
                    onClick={() => setSelected(r.revision)}
                  >
                    Revision {r.revision} · {r.issued_at ? 'Issued' : 'Draft'}
                  </Button>
                ))}
              </Section>
              <DialogButton
                label="Delete quotation"
                variant="danger"
                disabled={busy}
                dialog={(close) => (
                  <ActionDialog
                    title={`Delete ${quote.reference}?`}
                    body="All its revisions and issued PDFs are deleted permanently. A PDF you've already sent stays with whoever has it."
                    confirm="Delete quotation"
                    danger
                    done="Quotation deleted."
                    onClose={close}
                    run={remove}
                  />
                )}
              />
            </div>
          </div>
        </>
      )}
    </>
  );
}
