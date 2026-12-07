import { useQueryClient } from '@tanstack/react-query';
import { useRef, useState, type FormEvent } from 'react';
import { Link, useSearchParams } from 'react-router';
import { api } from '../../api/client';
import { ApiProblem, unwrap } from '../../api/problem';
import { useAnnounce } from '../../app/announce';
import { useOverview, useStageList } from '../../app/data';
import { useOrg } from '../../app/org';
import { Button, Notice, PageHeader, QueryState, TextField } from '../../components';
import { LineList } from '../tasks/LineList';

const FORM = 'stage-list';
// The most stages a company can have (owner, 2026-12-07).
export const MOST_STAGES = 20;

interface Draft {
  name: string;
  checklist: string[];
  photos: string[];
}

/*
  F19: the company's list of stages, 1 to 20, one open at a time
  ----------------------------------------------------------------------
  - the open stage is in the address (`?stage=3`), so Back works
  - rename, add, remove and reorder here, then save the whole list at
    once with the version it was read at; a save from another tab in
    between is refused, and the page reloads the list
  - running projects keep the stages they started with; the list is
    for projects verified after the save
*/
export function StagesPage() {
  const { orgId } = useOrg();
  const list = useStageList(orgId);
  return (
    <QueryState query={list}>
      {/* Keyed by the saved version, so a save or a reload starts clean. */}
      {(data) => <StagesEditor key={data.version} saved={data.stages} version={data.version} />}
    </QueryState>
  );
}

function StagesEditor({ saved, version }: { saved: Draft[]; version: number }) {
  const { orgId, to } = useOrg();
  const client = useQueryClient();
  const announce = useAnnounce();
  const overview = useOverview(orgId);
  const running = overview.data?.installs_running;
  const [params, setParams] = useSearchParams();
  const [stages, setStages] = useState<Draft[]>(() =>
    saved.map(({ name, checklist, photos }) => ({ name, checklist, photos })),
  );
  const [nameError, setNameError] = useState<string>();
  const [problem, setProblem] = useState<ApiProblem | null>(null);
  const [busy, setBusy] = useState(false);
  const sending = useRef(false);

  const index = Math.min(stages.length, Math.max(1, Number(params.get('stage')) || 1));
  const open = stages[index - 1];

  function pick(n: number) {
    setNameError(undefined);
    setParams({ stage: String(n) }, { replace: true });
  }

  function change(patch: Partial<Draft>) {
    setStages((all) => all.map((s, i) => (i === index - 1 ? { ...s, ...patch } : s)));
  }

  function add() {
    if (stages.length >= MOST_STAGES) return;
    setStages((all) => [...all, { name: `Stage ${all.length + 1}`, checklist: [], photos: [] }]);
    pick(stages.length + 1);
  }

  function remove() {
    if (stages.length <= 1) return;
    setStages((all) => all.filter((_, i) => i !== index - 1));
    pick(Math.max(1, index - 1));
  }

  function move(by: -1 | 1) {
    const to = index - 1 + by;
    if (to < 0 || to >= stages.length) return;
    setStages((all) => {
      const next = [...all];
      [next[index - 1], next[to]] = [next[to], next[index - 1]];
      return next;
    });
    pick(to + 1);
  }

  async function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (sending.current) return;
    setProblem(null);
    const blank = stages.findIndex((s) => !s.name.trim());
    if (blank >= 0) {
      pick(blank + 1);
      setNameError('Give the stage a name.');
      return;
    }
    setNameError(undefined);
    sending.current = true;
    setBusy(true);
    try {
      const result = await unwrap(
        api.PUT('/orgs/{org_id}/admin/stages', {
          params: { path: { org_id: orgId } },
          body: {
            stages: stages.map((s) => ({ ...s, name: s.name.trim() })),
            version,
          },
        }),
      );
      // The new version at once, so a second save can't look stale.
      client.setQueryData(['org', orgId, 'stages'], result);
      // Stage names show everywhere: every list reads them again.
      void client.invalidateQueries({ queryKey: ['org', orgId] });
      announce('Stages saved. Projects verified from now on use them.');
    } catch (error) {
      setProblem(
        error instanceof ApiProblem
          ? error
          : new ApiProblem(0, 'unknown', 'Something went wrong. Try again.'),
      );
    } finally {
      sending.current = false;
      setBusy(false);
    }
  }

  const changed = problem?.code === 'stages.changed';

  return (
    <>
      <PageHeader
        title="Stages"
        meta={
          <>
            <Link to={to('settings')}>Settings</Link> · {stages.length} install{' '}
            {stages.length === 1 ? 'stage' : 'stages'}
          </>
        }
        actions={
          <Button type="submit" form={FORM} variant="primary" compact icon="check" disabled={busy}>
            Save stages
          </Button>
        }
      />
      <Notice
        tone="info"
        title={
          running
            ? `${running} running ${running === 1 ? 'project keeps its' : 'projects keep their'} own stages.`
            : 'Running projects keep the stages they started with.'
        }
        body="This list is for projects you verify after saving it."
      />
      {problem && (
        <Notice
          tone="danger"
          announce
          title={changed ? 'The stages were changed in another tab.' : problem.message}
          body={
            changed
              ? 'Load the saved stages, then make your change again.'
              : Object.values(problem.fields).join(' ')
          }
          action={
            changed && (
              <Button
                compact
                onClick={() =>
                  void client.invalidateQueries({ queryKey: ['org', orgId, 'stages'] })
                }
              >
                Load the saved stages
              </Button>
            )
          }
        />
      )}
      <div className="stages-edit">
        <nav className="card stages-card" aria-label="Stages">
          <h2 className="eyebrow">Stages</h2>
          <ol className="stage-list stage-pick">
            {stages.map((s, i) => (
              <li key={i}>
                <Link
                  to={`${to('settings/stages')}?stage=${i + 1}`}
                  aria-current={i + 1 === index ? 'true' : undefined}
                  replace
                  onClick={() => setNameError(undefined)}
                >
                  <span className="stage-number">{i + 1}</span>
                  {s.name || 'Unnamed'}
                </Link>
              </li>
            ))}
          </ol>
          <Button compact icon="plus" onClick={add} disabled={busy || stages.length >= MOST_STAGES}>
            Add stage
          </Button>
          {stages.length >= MOST_STAGES && (
            <p className="cell-sub">{MOST_STAGES} stages is the most.</p>
          )}
        </nav>
        <form
          id={FORM}
          className="card form stage-form"
          aria-label={`Stage ${index}`}
          onSubmit={(event) => void save(event)}
          noValidate
        >
          <div className="card-head">
            <h2 className="card-title">
              Stage {index} · {open.name || 'Unnamed'}
            </h2>
            <span className="cell-sub">Used when you create a task for this stage</span>
          </div>
          <TextField
            label="Name"
            required
            maxLength={40}
            value={open.name}
            error={nameError}
            help="Shown to your team and customers wherever this stage is named."
            onChange={(e) => change({ name: e.target.value })}
          />
          <LineList
            title="Photos the installer must add"
            item="Photo"
            icon="camera"
            chips
            max={60}
            lines={open.photos}
            onChange={(photos) => change({ photos })}
          />
          <LineList
            title="Checklist"
            item="Item"
            icon="tasks"
            max={120}
            lines={open.checklist}
            onChange={(checklist) => change({ checklist })}
          />
          <div className="actions-row stage-moves">
            <Button compact onClick={() => move(-1)} disabled={busy || index === 1}>
              Move up
            </Button>
            <Button compact onClick={() => move(1)} disabled={busy || index === stages.length}>
              Move down
            </Button>
            <Button
              compact
              variant="danger"
              className="stage-remove"
              onClick={remove}
              disabled={busy || stages.length <= 1}
            >
              Remove stage
            </Button>
          </div>
          {busy && (
            <p className="cell-sub" role="status">
              Saving…
            </p>
          )}
        </form>
      </div>
    </>
  );
}
