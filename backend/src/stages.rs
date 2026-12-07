/*
    A company's install stages, and each project's copy (F19)
    --------------------------------------------------------------------
    - a company has 1 to `MOST` stages, in order; with no rows in
      `org_stages` it has the 7 `DEFAULT` ones with empty templates
    - a project (customer) keeps a copy taken at KYC approval
      (`snapshot`), so a later change to the company's list never moves
      a running project; `for_customer` reads it
    - read inside the caller's company scope, like every company table
*/

use sqlx::PgConnection;
use uuid::Uuid;

use crate::error::ApiResult;

// The most stages a company can have (owner, 2026-12-07).
pub const MOST: usize = 20;

// The standard names, until a company changes them.
pub const DEFAULT: [&str; 7] = [
    "Site survey",
    "Structure",
    "Panel installation",
    "Wiring and inverter",
    "Earthing",
    "Net meter",
    "Handover",
];

// One stage: its name and what a new task at it asks for.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Template {
    pub name: String,
    pub checklist: Vec<String>,
    pub photos: Vec<String>,
}

// The company's stages, in order.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Stages(Vec<Template>);

impl Default for Stages {
    fn default() -> Self {
        Stages(
            DEFAULT
                .iter()
                .map(|name| Template {
                    name: (*name).to_owned(),
                    checklist: Vec::new(),
                    photos: Vec::new(),
                })
                .collect(),
        )
    }
}

impl Stages {
    pub fn new(templates: Vec<Template>) -> Self {
        Stages(templates)
    }

    // How many, from 1 to `MOST`.
    pub fn count(&self) -> i32 {
        self.0.len() as i32
    }

    // The name of a stage from 1, or None outside 1..=count.
    pub fn name(&self, index: i32) -> Option<&str> {
        let i = usize::try_from(index).ok()?.checked_sub(1)?;
        self.0.get(i).map(|t| t.name.as_str())
    }

    // The name of a stage, with the index brought into 1..=count.
    pub fn name_at(&self, index: i32) -> &str {
        self.name(index.clamp(1, self.count().max(1)))
            .unwrap_or_default()
    }

    // "Stage 2 · Structure", for an index from 1.
    pub fn line(&self, index: i32) -> Option<String> {
        Some(format!("Stage {index} · {}", self.name(index)?))
    }

    pub fn names(&self) -> Vec<String> {
        self.0.iter().map(|t| t.name.clone()).collect()
    }

    pub fn templates(&self) -> &[Template] {
        &self.0
    }
}

/*
    "Stage 2 · Mounting": with the project's own name for the stage
    (from `customer_stages`) when it has a copy, else the company's
*/
pub fn line(index: i32, own: Option<&str>, company: &Stages) -> Option<String> {
    match own {
        Some(name) => Some(format!("Stage {index} · {name}")),
        None => company.line(index),
    }
}

type Row = (String, Vec<String>, Vec<String>);

fn from_rows(rows: Vec<Row>) -> Option<Stages> {
    (!rows.is_empty()).then(|| {
        Stages(
            rows.into_iter()
                .map(|(name, checklist, photos)| Template {
                    name,
                    checklist,
                    photos,
                })
                .collect(),
        )
    })
}

/*
    The current list of the company whose scope `conn` is in
    (`app_org_id()`): what new projects get. Outside a company scope
    there are no rows, so the defaults come back
*/
pub async fn load(conn: &mut PgConnection) -> ApiResult<Stages> {
    let rows: Vec<Row> = sqlx::query_as(
        "SELECT name, checklist, photos FROM org_stages
         WHERE org_id = app_org_id() ORDER BY position",
    )
    .fetch_all(conn)
    .await?;
    Ok(from_rows(rows).unwrap_or_default())
}

// The company's list version: raised by each save of the list.
pub async fn version(conn: &mut PgConnection) -> ApiResult<i32> {
    Ok(
        sqlx::query_scalar("SELECT stages_version FROM orgs WHERE id = app_org_id()")
            .fetch_optional(conn)
            .await?
            .unwrap_or(0),
    )
}

/*
    A project's own stages: its copy. A customer not yet approved has
    none, and gets the company's current list
*/
pub async fn for_customer(conn: &mut PgConnection, customer_id: Uuid) -> ApiResult<Stages> {
    let rows: Vec<Row> = sqlx::query_as(
        "SELECT name, checklist, photos FROM customer_stages
         WHERE customer_id = $1 ORDER BY position",
    )
    .bind(customer_id)
    .fetch_all(&mut *conn)
    .await?;
    match from_rows(rows) {
        Some(stages) => Ok(stages),
        None => load(conn).await,
    }
}

/*
    Copies the company's current list to a project (at KYC approval),
    replacing any copy it had, and sets its count and list version
*/
pub async fn snapshot(conn: &mut PgConnection, org_id: Uuid, customer_id: Uuid) -> ApiResult<()> {
    // Locks the company's row first: a save of the list (which updates it)
    // can't commit between reading the version and the list.
    let version: i32 =
        sqlx::query_scalar("SELECT stages_version FROM orgs WHERE id = $1 FOR SHARE")
            .bind(org_id)
            .fetch_one(&mut *conn)
            .await?;
    let stages = load(&mut *conn).await?;
    sqlx::query("DELETE FROM customer_stages WHERE customer_id = $1")
        .bind(customer_id)
        .execute(&mut *conn)
        .await?;
    for (t, position) in stages.0.iter().zip(1i16..) {
        sqlx::query(
            "INSERT INTO customer_stages (org_id, customer_id, position, name, checklist, photos)
             VALUES ($1, $2, $3, $4, $5, $6)",
        )
        .bind(org_id)
        .bind(customer_id)
        .bind(position)
        .bind(&t.name)
        .bind(&t.checklist)
        .bind(&t.photos)
        .execute(&mut *conn)
        .await?;
    }
    sqlx::query("UPDATE customers SET stage_count = $2, stages_version = $3 WHERE id = $1")
        .bind(customer_id)
        .bind(stages.count())
        .bind(version)
        .execute(&mut *conn)
        .await?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn default_names_and_lines() {
        let s = Stages::default();
        assert_eq!(s.line(1).unwrap(), "Stage 1 · Site survey");
        assert_eq!(s.line(2).unwrap(), "Stage 2 · Structure");
        assert_eq!(s.line(7).unwrap(), "Stage 7 · Handover");
        assert!(s.line(0).is_none());
        assert!(s.line(8).is_none());
        assert_eq!(s.name_at(99), "Handover");
        assert_eq!(s.name_at(-3), "Site survey");
        assert_eq!(s.count(), 7);
    }
}
