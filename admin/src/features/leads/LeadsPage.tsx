import { Link, useSearchParams } from 'react-router';
import { api } from '../../api/client';
import { unwrap } from '../../api/problem';
import type { LeadStatus, LeadSummary, Member } from '../../api/types';
import { useAgents, usePages } from '../../app/data';
import { useOrg } from '../../app/org';
import {
  DialogButton,
  Icon,
  PageHeader,
  PagedTable,
  StatusPill,
  readFilter,
} from '../../components';
import { formatWhen } from '../../lib/format';
import { LEAD } from '../../lib/labels';
import { Search } from '../customers/CustomersPage';
import { useReview } from '../inbox/queries';
import { ChooseAgentDialog, GiveDialog } from './LeadDialogs';

const FILTERS: { value: LeadStatus | ''; label: string }[] = [
  { value: 'new', label: LEAD.new.label },
  { value: 'contacted', label: LEAD.contacted.label },
  { value: 'won', label: LEAD.won.label },
  { value: 'lost', label: LEAD.lost.label },
  { value: '', label: 'All' },
];

// More agents than this, and "Give to" opens a list instead of chips.
const AGENT_CHIPS = 4;

/*
  F20: the company's landing-page leads, newest first, as a table to
  work down: who, where they stand, where they came from, who has them,
  when they arrived, and a call
*/
export function LeadsPage() {
  const { orgId, to } = useOrg();
  // The same count the sidebar shows: new leads waiting for someone.
  const waiting = useReview(orgId).data?.leads.length;
  const [params, setParams] = useSearchParams();
  const status = readFilter(params.get('status'), FILTERS, 'new');
  const q = params.get('q') ?? '';
  const agents = useAgents(orgId);
  const leads = usePages(orgId, ['leads', status, q], (cursor, signal) =>
    unwrap(
      api.GET('/orgs/{org_id}/leads', {
        params: {
          path: { org_id: orgId },
          query: { status: status || undefined, q: q || undefined, cursor },
        },
        signal,
      }),
    ),
  );

  function search(value: string) {
    const next = new URLSearchParams(params);
    if (value) next.set('q', value);
    else next.delete('q');
    setParams(next);
  }

  return (
    <>
      <PageHeader title="Leads" meta="From your landing page" />
      <div className="toolbar">
        <nav className="chips" aria-label="Status">
          {FILTERS.map((option) => (
            <Link
              key={option.value || 'all'}
              className="chip"
              to={`${to('leads')}?status=${option.value || 'all'}`}
              aria-current={option.value === status ? 'true' : undefined}
            >
              {option.value && (
                <span className={`dot lead-dot-${option.value}`} aria-hidden="true" />
              )}
              {option.label}
              {option.value === 'new' && !!waiting && <span className="chip-count">{waiting}</span>}
            </Link>
          ))}
        </nav>
        <Search value={q} onSearch={search} placeholder="Name, phone, email or city" />
      </div>
      <div className="card card-list leads-table">
        <PagedTable
          query={leads}
          caption="Leads"
          rowKey={(lead) => lead.id}
          empty={
            q
              ? 'No lead matches that.'
              : status === 'new'
                ? 'No new leads. They arrive here the moment someone fills your landing page.'
                : 'No leads here.'
          }
          columns={[
            {
              label: 'Lead',
              render: (lead) => (
                <span className="cell-main">
                  <Link className="row-title row-link" to={to(`leads/${lead.id}`)}>
                    {lead.name}
                  </Link>
                  <span className="cell-sub t-num">{lead.phone}</span>
                </span>
              ),
            },
            {
              label: 'Status',
              render: (lead) => <StatusPill {...LEAD[lead.status]} />,
            },
            {
              label: 'Source',
              render: (lead) => (
                <span className="cell-main">
                  <span>{lead.source}</span>
                  {lead.city && <span className="cell-sub">{lead.city}</span>}
                </span>
              ),
            },
            {
              label: 'Agent',
              render: (lead) => <GiveTo lead={lead} agents={agents.data ?? []} />,
            },
            {
              label: 'Received',
              render: (lead) => <span className="cell-sub">{formatWhen(lead.received_at)}</span>,
            },
            {
              label: 'Call',
              end: true,
              render: (lead) => (
                <a className="sc-btn sc-btn-compact" href={`tel:+91${lead.phone}`}>
                  <Icon name="phone" size={16} />
                  <span>
                    Call <span className="visually-hidden">{lead.phone}</span>
                  </span>
                </a>
              ),
            },
          ]}
        />
      </div>
      <p className="list-hint">
        Each lead comes from your landing page with the key in{' '}
        <Link to={to('settings')}>Settings</Link>. Give it to a Sales Agent and they call from the
        app.
      </p>
    </>
  );
}

/** The design's "Give to" chips, one per agent; the one who has it is marked. */
function GiveTo({ lead, agents }: { lead: LeadSummary; agents: Member[] }) {
  if (!agents.length) {
    return <span className="cell-sub">Add a Sales Agent in Team to hand out leads.</span>;
  }
  return (
    <div className="give-to" role="group" aria-label={`Give ${lead.name} to`}>
      <span className="cell-sub">{lead.agent_name ? 'With' : 'Give to'}</span>
      {agents.length > AGENT_CHIPS ? (
        <DialogButton
          label={lead.agent_name ?? 'Choose an agent'}
          compact
          dialog={(close) => <ChooseAgentDialog lead={lead} agents={agents} onClose={close} />}
        />
      ) : (
        agents.map((agent) =>
          agent.user_id === lead.agent_id ? (
            <span key={agent.user_id} className="chip give-chip" aria-current="true">
              {agent.name.split(' ')[0]}
            </span>
          ) : (
            <DialogButton
              key={`${agent.user_id}-${lead.agent_id ?? ''}`}
              label={agent.name.split(' ')[0]}
              compact
              dialog={(close) => <GiveDialog lead={lead} agent={agent} onClose={close} />}
            />
          ),
        )
      )}
    </div>
  );
}
