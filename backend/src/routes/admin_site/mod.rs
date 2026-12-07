/*
    What the admin website reads (docs/features/admin-website.md, W2-W4)
    --------------------------------------------------------------------
    - `/orgs/{org_id}/admin/...`, the company's admin only
      (`OrgMember<Admins>`). Kept apart from the app's endpoints, whose
      roles and shapes don't change
    - each query names the company, and runs in its row-level security
      scope as well: another company's record is 404
    - the decisions are `routes/admin.rs`. Here: the reads, and the three
      writes only the website has (stage, price, settings)
    - files are 15-minute links. Of a payout account, only the last 4
      digits ever leave the server (owner, 2026-11-22)
*/

mod customers;
mod money;
mod overview;
mod plan;
mod settings;
mod tasks;

use serde::Serialize;
use utoipa::ToSchema;
use utoipa_axum::router::OpenApiRouter;
use uuid::Uuid;

use crate::{AppState, error::ApiResult, routes::uploads, stages::Stages, storage::Storage};

pub fn router() -> OpenApiRouter<AppState> {
    OpenApiRouter::new()
        .merge(customers::router())
        .merge(tasks::router())
        .merge(money::router())
        .merge(overview::router())
        .merge(settings::router())
        .merge(plan::router())
}

const ERRORS: &str = "Error, as RFC 9457 problem details.";

// The contract's `AdminFile`.
#[derive(Debug, Serialize, ToSchema)]
pub struct AdminFile {
    pub url: String,
    // As the sender declared it.
    pub content_type: String,
    pub size_bytes: i64,
}

impl AdminFile {
    fn sign(
        storage: Option<&Storage>,
        org_id: Uuid,
        key: &str,
        content_type: String,
        size_bytes: i64,
    ) -> ApiResult<Self> {
        Ok(AdminFile {
            url: uploads::read_url(storage, org_id, key)?,
            content_type,
            size_bytes,
        })
    }
}

// The contract's `AdminStage`.
#[derive(Debug, Serialize, ToSchema)]
pub struct AdminStage {
    pub index: i32,
    pub count: i32,
    pub name: String,
    // Its stages' names or order differ from the company's current list
    // (F19); a checklist or photo change doesn't count.
    pub older_list: bool,
}

/*
    A project's stage, from its own copy (`ProjectStage` columns); the
    company's list only names it for a project without a copy
*/
#[derive(Debug, sqlx::FromRow)]
pub struct ProjectStage {
    pub stage_count: i32,
    pub stage_name: Option<String>,
    pub older_list: bool,
}

// The SQL for `ProjectStage`, for a row `c` of customers, at stage `$at`.
macro_rules! project_stage {
    ($at:literal) => {
        concat!(
            "c.stage_count,
             (SELECT cs.name FROM customer_stages cs
              WHERE cs.customer_id = c.id AND cs.position = ",
            $at,
            ") AS stage_name,
             (SELECT array_agg(cs.name ORDER BY cs.position) FROM customer_stages cs
              WHERE cs.customer_id = c.id)
             IS DISTINCT FROM coalesce(
                 (SELECT array_agg(os.name ORDER BY os.position) FROM org_stages os
                  WHERE os.org_id = c.org_id),
                 ARRAY['Site survey', 'Structure', 'Panel installation', 'Wiring and inverter',
                       'Earthing', 'Net meter', 'Handover'])
             AND EXISTS (SELECT 1 FROM customer_stages cs WHERE cs.customer_id = c.id)
             AS older_list"
        )
    };
}
pub(crate) use project_stage;

/*
    Where a running project `c` sits on the company's current list
    (`$names`, a text[] of its stage names): the first stage with the
    same name as the project's own stage, 0 if none has it (removed or
    renamed since). So adding or reordering stages keeps every project
    in its place on the overview and the Projects filter (F19)
*/
macro_rules! place_on_list {
    ($names:literal) => {
        concat!(
            "coalesce((SELECT min(n.p) FROM unnest(", $names, "::text[]) WITH ORDINALITY n(name, p)
                       WHERE lower(n.name) = lower(coalesce(
                           (SELECT cs.name FROM customer_stages cs
                            WHERE cs.customer_id = c.id AND cs.position = coalesce(c.stage_index, 1)),
                           (", $names, "::text[])[coalesce(c.stage_index, 1)]))), 0)::int"
        )
    };
}
pub(crate) use place_on_list;

impl AdminStage {
    fn at(index: i32, own: &ProjectStage, stages: &Stages) -> Self {
        let index = index.clamp(1, own.stage_count.max(1));
        AdminStage {
            index,
            count: own.stage_count,
            name: own
                .stage_name
                .clone()
                .unwrap_or_else(|| stages.name_at(index).to_owned()),
            older_list: own.older_list,
        }
    }
}
