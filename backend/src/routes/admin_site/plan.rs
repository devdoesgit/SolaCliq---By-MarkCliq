/*
    Changing a project's payment plan (F26)
    --------------------------------------------------------------------
    - the whole plan is sent: price, subsidy and every instalment, so a
      new price and its instalments change together
    - paid and claimed instalments are locked: each stays, at its place,
      with its amount (claimed: the customer says they sent that amount)
    - the payments are locked before anything is read, as confirming one
      does, so an edit and a confirmation can't cross
*/

use std::collections::HashSet;

use axum::{Json, extract::State};
use chrono::{Duration, NaiveDate};
use serde::Deserialize;
use utoipa::ToSchema;
use utoipa_axum::{router::OpenApiRouter, routes};
use uuid::Uuid;

use super::ERRORS;
use crate::{
    AppState,
    error::{ApiError, ApiResult},
    extract::{ApiJson, ApiPath},
    notify::{self, Kind, Links},
    org::{Admins, OrgMember},
    plan::{self, Instalment},
    routes::{
        admin::{Done, check_price, conflict, today},
        install::PaymentStatus,
        quotes::rupees,
    },
};

pub fn router() -> OpenApiRouter<AppState> {
    OpenApiRouter::new().routes(routes!(set_plan))
}

#[derive(Debug, Deserialize)]
struct CustomerPath {
    #[allow(dead_code)]
    org_id: Uuid,
    customer_id: Uuid,
}

// The contract's `PlanSet`.
#[derive(Debug, Deserialize, ToSchema)]
pub struct PlanSet {
    // Paise.
    pub total: i64,
    pub subsidy: i64,
    // In order; the first is the advance.
    pub instalments: Vec<Instalment>,
}

// An instalment as it is on the project now.
#[derive(sqlx::FromRow)]
struct Current {
    id: Uuid,
    position: i32,
    amount: i64,
    status: PaymentStatus,
    due_on: Option<NaiveDate>,
}

fn locked() -> ApiError {
    conflict("plan.locked", "Paid and claimed instalments can't change")
}

#[utoipa::path(
    put,
    path = "/orgs/{org_id}/admin/customers/{customer_id}/plan",
    operation_id = "adminSetCustomerPlan",
    tag = "admin",
    params(
        ("org_id" = Uuid, Path, description = "The company."),
        ("customer_id" = Uuid, Path, description = "The customer."),
    ),
    request_body = PlanSet,
    responses(
        (status = 200, description = "Changed.", body = Done),
        (status = 401, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 403, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 404, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 409, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
        (status = 422, description = ERRORS, body = crate::error::Problem, content_type = "application/problem+json"),
    ),
)]
async fn set_plan(
    State(state): State<AppState>,
    admin: OrgMember<Admins>,
    ApiPath(path): ApiPath<CustomerPath>,
    ApiJson(req): ApiJson<PlanSet>,
) -> ApiResult<Json<Done>> {
    check_price(req.total, Some(req.subsidy))?;
    let parts = plan::check(req.total, &req.instalments)?;
    let mut seen = HashSet::new();
    if parts.iter().filter_map(|p| p.id).any(|id| !seen.insert(id)) {
        return Err(
            ApiError::validation(Vec::new()).field("instalments", "An instalment is listed twice.")
        );
    }

    let mut tx = admin.begin(&state.db).await?;
    let customer: Option<Uuid> =
        sqlx::query_scalar("SELECT user_id FROM customers WHERE org_id = $1 AND id = $2")
            .bind(admin.org_id)
            .bind(path.customer_id)
            .fetch_optional(&mut *tx)
            .await?
            .ok_or_else(ApiError::not_found)?;
    let install: Uuid = sqlx::query_scalar(
        "SELECT id FROM installs WHERE org_id = $1 AND customer_id = $2 FOR UPDATE",
    )
    .bind(admin.org_id)
    .bind(path.customer_id)
    .fetch_optional(&mut *tx)
    .await?
    .ok_or_else(|| conflict("plan.none", "This project has no payments yet"))?;
    let current: Vec<Current> = sqlx::query_as(
        "SELECT id, position, amount, status, due_on FROM install_payments
         WHERE install_id = $1 ORDER BY position FOR UPDATE",
    )
    .bind(install)
    .fetch_all(&mut *tx)
    .await?;

    // Every id sent is one of this project's instalments.
    for (i, part) in parts.iter().enumerate() {
        if part
            .id
            .is_some_and(|id| !current.iter().any(|c| c.id == id))
        {
            return Err(ApiError::validation(Vec::new())
                .field(&format!("instalments[{i}].id"), "Not on this project."));
        }
    }
    // Paid and claimed ones stay, at the same place, for the same amount.
    for c in current
        .iter()
        .filter(|c| matches!(c.status, PaymentStatus::Paid | PaymentStatus::Claimed))
    {
        let kept = parts.get(c.position as usize);
        if !kept.is_some_and(|p| p.id == Some(c.id) && p.amount == c.amount) {
            return Err(locked());
        }
    }

    sqlx::query("UPDATE installs SET total = $2, subsidy = $3 WHERE id = $1")
        .bind(install)
        .bind(req.total)
        .bind(req.subsidy)
        .execute(&mut *tx)
        .await?;
    let kept: Vec<Uuid> = parts.iter().filter_map(|p| p.id).collect();
    sqlx::query("DELETE FROM install_payments WHERE install_id = $1 AND NOT (id = ANY($2))")
        .bind(install)
        .bind(&kept)
        .execute(&mut *tx)
        .await?;
    // Out of the way first: (install, position) is unique.
    sqlx::query("UPDATE install_payments SET position = -1 - position WHERE install_id = $1")
        .bind(install)
        .execute(&mut *tx)
        .await?;

    let advance_due = today() + Duration::days(7);
    let mut asked = Vec::new();
    for (position, part) in parts.iter().enumerate() {
        match part.id.and_then(|id| current.iter().find(|c| c.id == id)) {
            Some(c) => {
                /*
                    The first place is the advance: an instalment moved
                    there is asked for now, if it wasn't already
                */
                let status = if position == 0 && c.status == PaymentStatus::Later {
                    PaymentStatus::Due
                } else {
                    c.status
                };
                let due_on = match (position, c.due_on) {
                    (0, None) => Some(advance_due),
                    (_, due_on) => due_on,
                };
                sqlx::query(
                    "UPDATE install_payments
                     SET position = $2, label = $3, detail = $4, amount = $5,
                         status = $6, due_on = $7
                     WHERE id = $1",
                )
                .bind(c.id)
                .bind(position as i32)
                .bind(&part.label)
                .bind(&part.detail)
                .bind(part.amount)
                .bind(status)
                .bind(due_on)
                .execute(&mut *tx)
                .await?;
                let newly = status == PaymentStatus::Due && c.status != PaymentStatus::Due;
                let changed = c.status == PaymentStatus::Due && c.amount != part.amount;
                if newly || changed {
                    asked.push((newly, part.amount, due_on));
                }
            }
            None => {
                let (status, due_on) = if position == 0 {
                    (PaymentStatus::Due, Some(advance_due))
                } else {
                    (PaymentStatus::Later, None)
                };
                sqlx::query(
                    "INSERT INTO install_payments (id, org_id, install_id, position, label,
                                                   detail, amount, due_on, status)
                     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)",
                )
                .bind(Uuid::now_v7())
                .bind(admin.org_id)
                .bind(install)
                .bind(position as i32)
                .bind(&part.label)
                .bind(&part.detail)
                .bind(part.amount)
                .bind(due_on)
                .bind(status)
                .execute(&mut *tx)
                .await?;
                if status == PaymentStatus::Due {
                    asked.push((true, part.amount, due_on));
                }
            }
        }
    }

    // The customer hears of each amount they're now asked for.
    if let Some(user) = customer {
        for (newly, amount, due_on) in asked {
            let amount = rupees(amount);
            let body = match due_on {
                Some(day) => format!("{amount} by {}", day.format("%-d %b")),
                None => amount,
            };
            let title = if newly {
                "Payment due"
            } else {
                "Amount changed"
            };
            notify::add(
                &mut tx,
                admin.org_id,
                user,
                Kind::PaymentDue,
                title,
                &body,
                Links::default(),
            )
            .await?;
        }
    }
    tx.commit().await?;
    tracing::info!(org_id = %admin.org_id, customer_id = %path.customer_id,
                   by = %admin.user_id, "payment plan changed");
    Ok(Json(Done {
        id: path.customer_id,
        reference: None,
    }))
}
