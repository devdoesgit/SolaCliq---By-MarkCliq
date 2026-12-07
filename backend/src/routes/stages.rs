/*
    Each company's install stages (F19)
    --------------------------------------------------------------------
    - every member reads the company's list: what new projects get
    - the company's admin saves the whole list at once, 1 to 20 stages,
      with the `version` it was read at; an older version is 409
    - a project keeps the copy it started with (`crate::stages`); the
      admin reads it for a new task, the tracker and Move stage
    - the old one-stage save is retired: after a reorder its position
      could name another stage
*/

use axum::{Json, extract::State};
use serde::{Deserialize, Serialize};
use utoipa::ToSchema;
use utoipa_axum::{router::OpenApiRouter, routes};

use crate::{
    AppState,
    error::{ApiError, ApiResult},
    extract::{ApiJson, ApiPath},
    org::{Admins, OrgMember},
    routes::admin::conflict,
    stages::{self, Stages, Template},
};
use uuid::Uuid;

const ERRORS: &str = "Error, as RFC 9457 problem details.";

const NAME_MAX: usize = 40;
const CHECKLIST_MAX: usize = 20;
const CHECK_MAX: usize = 120;
const PHOTOS_MAX: usize = 8;
const PHOTO_MAX: usize = 60;

pub fn router() -> OpenApiRouter<AppState> {
    OpenApiRouter::new()
        .routes(routes!(list_stages))
        .routes(routes!(set_stages))
        .routes(routes!(customer_stages))
        .routes(routes!(set_stage))
}

// The contract's `Stage`.
#[derive(Debug, Serialize, ToSchema)]
pub struct Stage {
    pub index: i32,
    pub name: String,
    pub checklist: Vec<String>,
    pub photos: Vec<String>,
}

// The contract's `StageList`.
#[derive(Debug, Serialize, ToSchema)]
pub struct StageList {
    pub stages: Vec<Stage>,
    // The company's list: raised by each save. A project's copy: 0.
    pub version: i32,
}

impl StageList {
    fn of(stages: Stages, version: i32) -> Self {
        StageList {
            version,
            stages: stages
                .templates()
                .iter()
                .zip(1..)
                .map(|(t, index)| Stage {
                    index,
                    name: t.name.clone(),
                    checklist: t.checklist.clone(),
                    photos: t.photos.clone(),
                })
                .collect(),
        }
    }
}

// The contract's `StageListSet`.
#[derive(Debug, Deserialize, ToSchema)]
pub struct StageListSet {
    pub stages: Vec<StageTemplateSet>,
    pub version: i32,
}

// The contract's `StageTemplateSet`.
#[derive(Debug, Deserialize, ToSchema)]
pub struct StageTemplateSet {
    pub name: String,
    pub checklist: Vec<String>,
    pub photos: Vec<String>,
}

#[derive(Debug, Deserialize)]
struct StagePath {
    #[allow(dead_code)]
    index: i32,
}

#[derive(Debug, Deserialize)]
struct CustomerPath {
    customer_id: Uuid,
}

#[utoipa::path(
    get,
    path = "/orgs/{org_id}/stages",
    operation_id = "listStages",
    tag = "stages",
    params(("org_id" = Uuid, Path, description = "The company.")),
    responses(
        (status = 200, description = "The company's list, in order.", body = StageList),
        (status = 401, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 403, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
    ),
)]
async fn list_stages(
    State(state): State<AppState>,
    member: OrgMember,
) -> ApiResult<Json<StageList>> {
    let mut tx = member.begin(&state.db).await?;
    let stages = stages::load(&mut tx).await?;
    let version = stages::version(&mut tx).await?;
    tx.commit().await?;
    Ok(Json(StageList::of(stages, version)))
}

/*
    Trimmed, blanks dropped, each kept once in its first place. Too
    many, or one too long, is a 422 on that field
*/
fn clean(field: &str, items: &[String], most: usize, longest: usize) -> ApiResult<Vec<String>> {
    let mut out: Vec<String> = Vec::new();
    for item in items.iter().map(|i| i.trim()).filter(|i| !i.is_empty()) {
        if item.chars().count() > longest {
            return Err(ApiError::validation(Vec::new())
                .field(field, format!("Each one is up to {longest} characters.")));
        }
        if !out.iter().any(|o| o == item) {
            out.push(item.to_owned());
        }
    }
    if out.len() > most {
        return Err(ApiError::validation(Vec::new()).field(field, format!("Up to {most}.")));
    }
    Ok(out)
}

// One stage, checked: name 1 to 40 characters, items cleaned.
fn template(i: usize, req: &StageTemplateSet) -> ApiResult<Template> {
    let field = |f: &str| format!("stages[{i}].{f}");
    let name = req.name.trim();
    if name.is_empty() || name.chars().count() > NAME_MAX {
        return Err(ApiError::validation(Vec::new())
            .field(&field("name"), format!("1 to {NAME_MAX} characters.")));
    }
    Ok(Template {
        name: name.to_owned(),
        checklist: clean(
            &field("checklist"),
            &req.checklist,
            CHECKLIST_MAX,
            CHECK_MAX,
        )?,
        photos: clean(&field("photos"), &req.photos, PHOTOS_MAX, PHOTO_MAX)?,
    })
}

#[utoipa::path(
    put,
    path = "/orgs/{org_id}/admin/stages",
    operation_id = "adminSetStages",
    tag = "stages",
    params(("org_id" = Uuid, Path, description = "The company.")),
    request_body = StageListSet,
    responses(
        (status = 200, description = "The new list.", body = StageList),
        (status = 401, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 403, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 409, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 422, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
    ),
)]
async fn set_stages(
    State(state): State<AppState>,
    admin: OrgMember<Admins>,
    ApiJson(req): ApiJson<StageListSet>,
) -> ApiResult<Json<StageList>> {
    if req.stages.is_empty() || req.stages.len() > stages::MOST {
        return Err(ApiError::validation(Vec::new())
            .field("stages", format!("1 to {} stages.", stages::MOST)));
    }
    let list: Vec<Template> = req
        .stages
        .iter()
        .enumerate()
        .map(|(i, t)| template(i, t))
        .collect::<ApiResult<_>>()?;

    let mut tx = admin.begin(&state.db).await?;
    // Locks the company's row, so two saves go one after the other.
    let version: i32 = sqlx::query_scalar(
        "UPDATE orgs SET stages_version = stages_version + 1
         WHERE id = $1 AND stages_version = $2 RETURNING stages_version",
    )
    .bind(admin.org_id)
    .bind(req.version)
    .fetch_optional(&mut *tx)
    .await?
    .ok_or_else(|| {
        conflict(
            "stages.changed",
            "The stages were changed since you opened them",
        )
    })?;
    sqlx::query("DELETE FROM org_stages WHERE org_id = $1")
        .bind(admin.org_id)
        .execute(&mut *tx)
        .await?;
    for (t, position) in list.iter().zip(1i16..) {
        sqlx::query(
            "INSERT INTO org_stages (org_id, position, name, checklist, photos, updated_by)
             VALUES ($1, $2, $3, $4, $5, $6)",
        )
        .bind(admin.org_id)
        .bind(position)
        .bind(&t.name)
        .bind(&t.checklist)
        .bind(&t.photos)
        .bind(admin.user_id)
        .execute(&mut *tx)
        .await?;
    }
    tx.commit().await?;
    tracing::info!(org_id = %admin.org_id, by = %admin.user_id, count = list.len(), version, "stages changed");
    Ok(Json(StageList::of(Stages::new(list), version)))
}

#[utoipa::path(
    get,
    path = "/orgs/{org_id}/admin/customers/{customer_id}/stages",
    operation_id = "adminCustomerStages",
    tag = "stages",
    params(
        ("org_id" = Uuid, Path, description = "The company."),
        ("customer_id" = Uuid, Path, description = "The customer."),
    ),
    responses(
        (status = 200, description = "Done.", body = StageList),
        (status = 401, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 403, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 404, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
    ),
)]
async fn customer_stages(
    State(state): State<AppState>,
    admin: OrgMember<Admins>,
    ApiPath(path): ApiPath<CustomerPath>,
) -> ApiResult<Json<StageList>> {
    let mut tx = admin.begin(&state.db).await?;
    let found: bool = sqlx::query_scalar("SELECT EXISTS (SELECT 1 FROM customers WHERE id = $1)")
        .bind(path.customer_id)
        .fetch_one(&mut *tx)
        .await?;
    if !found {
        return Err(ApiError::not_found());
    }
    let stages = stages::for_customer(&mut tx, path.customer_id).await?;
    tx.commit().await?;
    Ok(Json(StageList::of(stages, 0)))
}

// Retired 2026-12-07: a position no longer names the same stage.
#[utoipa::path(
    put,
    path = "/orgs/{org_id}/admin/stages/{index}",
    operation_id = "adminSetStage",
    tag = "stages",
    params(
        ("org_id" = Uuid, Path, description = "The company."),
        ("index" = i32, Path, description = "The stage, from 1 to the company's count (at most 20).", minimum = 1, maximum = 20),
    ),
    request_body = StageTemplateSet,
    responses(
        (status = 401, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 403, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 409, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
    ),
)]
async fn set_stage(
    _admin: OrgMember<Admins>,
    ApiPath(_path): ApiPath<StagePath>,
) -> ApiResult<Json<StageList>> {
    Err(conflict(
        "stages.reload",
        "The stages changed. Reload the page",
    ))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn s(items: &[&str]) -> Vec<String> {
        items.iter().map(|i| (*i).to_owned()).collect()
    }

    #[test]
    fn blanks_go_and_repeats_are_kept_once() {
        let out = clean(
            "checklist",
            &s(&[" Fix rails ", "", "  ", "Fix rails", "Torque"]),
            20,
            120,
        )
        .unwrap();
        assert_eq!(out, s(&["Fix rails", "Torque"]));
    }

    #[test]
    fn too_many_or_too_long_is_refused() {
        assert!(clean("photos", &s(&["a", "b", "c"]), 2, 60).is_err());
        assert!(clean("photos", &s(&[&"x".repeat(61)]), 8, 60).is_err());
        // Repeats don't count towards the most.
        assert!(clean("photos", &s(&["a", "a", "a"]), 1, 60).is_ok());
    }
}
