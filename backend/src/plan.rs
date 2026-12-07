/*
    A project's payment plan (F26)
    --------------------------------------------------------------------
    - the admin sets it at KYC approval and can change it later; the
      customer sees the same instalments in the app
    - 1 to 6 instalments, each ₹1 or more, adding up to the total exactly
    - the first is the advance: asked for at once, and commissions wait
      for it to be paid; the rest are asked for by hand
*/

use chrono::NaiveDate;
use serde::Deserialize;
use sqlx::PgConnection;
use utoipa::ToSchema;
use uuid::Uuid;

use crate::{
    error::{ApiError, ApiResult},
    routes::install::default_plan,
};

pub const MOST: usize = 6;
const MIN_AMOUNT: i64 = 100;
const LABEL_MAX: usize = 60;
const DETAIL_MAX: usize = 80;

// The contract's `Instalment`: one line of the plan, as the admin sends it.
#[derive(Debug, Deserialize, ToSchema)]
pub struct Instalment {
    // An instalment already on the project; left out: a new one.
    pub id: Option<Uuid>,
    // "Advance".
    pub label: String,
    // When it falls due: "After net meter".
    pub detail: Option<String>,
    // Paise.
    pub amount: i64,
}

// An instalment that passed the checks.
#[derive(Debug, Clone)]
pub struct Part {
    pub id: Option<Uuid>,
    pub label: String,
    pub detail: Option<String>,
    pub amount: i64,
}

// The plan a project gets when the admin sends none: 30/60/10.
pub fn default_parts(total: i64) -> Vec<Part> {
    default_plan(total)
        .into_iter()
        .map(|(label, detail, amount)| Part {
            id: None,
            label: label.to_owned(),
            detail: Some(detail.to_owned()),
            amount,
        })
        .collect()
}

// Checks every line, then that they add up to the total.
pub fn check(total: i64, lines: &[Instalment]) -> ApiResult<Vec<Part>> {
    if lines.is_empty() || lines.len() > MOST {
        return Err(ApiError::validation(Vec::new()).field("instalments", "1 to 6 instalments."));
    }
    let mut error = ApiError::validation(Vec::new());
    let mut bad = false;
    let mut parts = Vec::with_capacity(lines.len());
    for (i, line) in lines.iter().enumerate() {
        let label = line.label.trim();
        if label.is_empty() || label.chars().count() > LABEL_MAX {
            error = error.field(&format!("instalments[{i}].label"), "1 to 60 characters.");
            bad = true;
        }
        let detail = line
            .detail
            .as_deref()
            .map(str::trim)
            .filter(|d| !d.is_empty());
        if detail.is_some_and(|d| d.chars().count() > DETAIL_MAX) {
            error = error.field(&format!("instalments[{i}].detail"), "Up to 80 characters.");
            bad = true;
        }
        if line.amount < MIN_AMOUNT {
            error = error.field(&format!("instalments[{i}].amount"), "₹1 or more.");
            bad = true;
        }
        parts.push(Part {
            id: line.id,
            label: label.to_owned(),
            detail: detail.map(str::to_owned),
            amount: line.amount,
        });
    }
    if bad {
        return Err(error);
    }
    // Checked sums: amounts near i64::MAX must not wrap round to the total.
    let sum = parts.iter().try_fold(0i64, |s, p| s.checked_add(p.amount));
    if sum != Some(total) {
        return Err(ApiError::new(
            axum::http::StatusCode::UNPROCESSABLE_ENTITY,
            "plan.sum",
            "The instalments don't add up to the total",
        ));
    }
    Ok(parts)
}

// Writes a new project's plan; the advance is due on `advance_due`.
pub async fn insert(
    conn: &mut PgConnection,
    org_id: Uuid,
    install_id: Uuid,
    parts: &[Part],
    advance_due: NaiveDate,
) -> ApiResult<()> {
    for (position, part) in parts.iter().enumerate() {
        sqlx::query(
            "INSERT INTO install_payments (id, org_id, install_id, position, label, detail,
                                           amount, due_on, status)
             VALUES ($1, $2, $3, $4, $5, $6, $7,
                     CASE WHEN $4 = 0 THEN $8 END,
                     CASE WHEN $4 = 0 THEN 'due' ELSE 'later' END::payment_status)",
        )
        .bind(Uuid::now_v7())
        .bind(org_id)
        .bind(install_id)
        .bind(position as i32)
        .bind(&part.label)
        .bind(&part.detail)
        .bind(part.amount)
        .bind(advance_due)
        .execute(&mut *conn)
        .await?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn line(amount: i64) -> Instalment {
        Instalment {
            id: None,
            label: "Part".into(),
            detail: None,
            amount,
        }
    }

    #[test]
    fn adds_up_or_refuses() {
        assert!(check(30_000, &[line(10_000), line(20_000)]).is_ok());
        assert!(check(30_000, &[line(10_000), line(10_000)]).is_err());
        assert!(check(i64::MAX, &[line(i64::MAX), line(i64::MAX)]).is_err());
        assert!(check(100, &[line(100)]).is_ok());
        assert!(check(150, &[line(50), line(100)]).is_err());
        assert!(check(700, &(0..7).map(|_| line(100)).collect::<Vec<_>>()).is_err());
        assert!(check(0, &[]).is_err());
    }

    #[test]
    fn the_default_adds_up() {
        for total in [1_000, 28_500_150, 99_999_999] {
            assert_eq!(
                default_parts(total).iter().map(|p| p.amount).sum::<i64>(),
                total
            );
        }
    }
}
