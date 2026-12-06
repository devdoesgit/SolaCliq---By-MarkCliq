/*
    Company quotations (F25)
    --------------------------------------------------------------------
    - the company's admin writes a quotation for one of its leads (the
      lead's contact details are copied in) or for anyone else
    - each quotation has numbered revisions. A revision is a draft until
      it's issued: then its PDF is made once, stored with it, and never
      changes, even if the company's name or logo does later. Changing
      an issued quotation means a new revision
    - drafts and packages carry a version: an edit names the version it
      started from, so two admins can't overwrite each other (409)
    - packages are a company's saved equipment, prices and terms, to
      start a quotation from; a quotation keeps its own copy
    - admins only; every query runs in the admin's company scope
*/
mod pdf;

use crate::{
    AppState, counter,
    error::{ApiError, ApiResult},
    extract::{ApiJson, ApiPath, ApiQuery},
    idempotency::{self, IdempotencyKey},
    india,
    org::{Admins, OrgMember},
    page::{Cursor, Page, PageInfo},
    scope::Tx,
};
use axum::{
    Json,
    extract::State,
    http::{StatusCode, header},
    response::{IntoResponse, Response},
};
use chrono::{DateTime, Days, NaiveDate, Utc};
use serde::{Deserialize, Serialize};
use sqlx::{FromRow, types::Json as DbJson};
use utoipa::ToSchema;
use utoipa_axum::{router::OpenApiRouter, routes};
use uuid::Uuid;

type Admin = OrgMember<Admins>;

#[derive(Serialize, Deserialize, ToSchema)]
pub struct QuotationLine {
    description: String,
    quantity: i32,
    unit_price: i64,
}

#[derive(Serialize, Deserialize, ToSchema)]
pub struct QuotationOffer {
    items: Vec<QuotationLine>,
    subsidy: i64,
    terms: String,
}

#[derive(Serialize, Deserialize, FromRow, ToSchema)]
pub struct QuotationRecipient {
    name: String,
    phone: String,
    email: String,
    location: String,
}

#[derive(Serialize, Deserialize, ToSchema)]
pub struct QuotationDraft {
    recipient: QuotationRecipient,
    offer: QuotationOffer,
    valid_until: NaiveDate,
}

#[derive(Deserialize, ToSchema)]
pub struct QuotationCreate {
    lead_id: Option<Uuid>,
    recipient: Option<QuotationRecipient>,
    offer: QuotationOffer,
    valid_until: NaiveDate,
}

#[derive(Deserialize, ToSchema)]
pub struct QuotationEdit {
    revision: i32,
    version: i32,
    draft: QuotationDraft,
}

#[derive(Deserialize, ToSchema)]
pub struct QuotationVersion {
    revision: i32,
    version: i32,
}

#[derive(Serialize, FromRow, ToSchema)]
pub struct QuotationRevision {
    revision: i32,
    version: i32,
    #[serde(skip_serializing_if = "Option::is_none")]
    issued_at: Option<DateTime<Utc>>,
    #[sqlx(json)]
    draft: QuotationDraft,
    total: i64,
}

#[derive(Serialize, ToSchema)]
pub struct QuotationDetail {
    id: Uuid,
    reference: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    lead_id: Option<Uuid>,
    revisions: Vec<QuotationRevision>,
}

#[derive(Serialize, FromRow, ToSchema)]
pub struct QuotationSummary {
    id: Uuid,
    reference: String,
    recipient: String,
    revision: i32,
    total: i64,
    issued: bool,
    created_at: DateTime<Utc>,
}

#[derive(Serialize, ToSchema)]
pub struct QuotationPage {
    items: Vec<QuotationSummary>,
    page: PageInfo,
}

#[derive(Serialize, FromRow, ToSchema)]
pub struct QuotationPackage {
    id: Uuid,
    name: String,
    #[sqlx(json)]
    offer: QuotationOffer,
    version: i32,
}

#[derive(Deserialize, ToSchema)]
pub struct QuotationPackageEdit {
    name: String,
    offer: QuotationOffer,
    version: i32,
}

#[derive(Deserialize)]
struct QuotePath {
    quote_id: Uuid,
}

#[derive(Deserialize)]
struct PdfPath {
    quote_id: Uuid,
    revision: i32,
}

#[derive(Deserialize)]
struct PackagePath {
    package_id: Uuid,
}

#[derive(Deserialize)]
struct ListQuery {
    lead_id: Option<Uuid>,
    cursor: Option<String>,
    limit: Option<i64>,
}

pub fn router() -> OpenApiRouter<AppState> {
    OpenApiRouter::new()
        .routes(routes!(list, create))
        .routes(routes!(get, edit, erase))
        .routes(routes!(issue))
        .routes(routes!(revise))
        .routes(routes!(download))
        .routes(routes!(packages))
        .routes(routes!(save_package, delete_package))
}
fn invalid(field: &str, message: &str) -> ApiError {
    ApiError::validation(vec![]).field(field, message)
}
fn conflict() -> ApiError {
    ApiError::new(
        StatusCode::CONFLICT,
        "quotation.changed",
        "This quotation or package has changed. Reload before continuing.",
    )
}
fn check_text(value: &str, field: &str, max: usize, required: bool) -> ApiResult<()> {
    if (required && value.trim().is_empty()) || value.chars().count() > max || value.contains('\0')
    {
        return Err(invalid(
            field,
            &format!("Enter {} to {max} characters.", usize::from(required)),
        ));
    }
    Ok(())
}
impl QuotationOffer {
    fn total(&self) -> ApiResult<i64> {
        if self.items.is_empty() || self.items.len() > 60 {
            return Err(invalid("items", "Include 1 to 60 items."));
        }
        let mut total = 0i64;
        for line in &self.items {
            check_text(&line.description, "description", 300, true)?;
            if !(1..=100_000).contains(&line.quantity)
                || !(0..=10_000_000_000).contains(&line.unit_price)
            {
                return Err(invalid("items", "Check quantities and unit prices."));
            }
            total += i64::from(line.quantity) * line.unit_price;
        }
        check_text(&self.terms, "terms", 4000, false)?;
        crate::routes::admin::check_price(total, Some(self.subsidy))?;
        Ok(total)
    }
}
// A quotation is valid from today (India) up to a year ahead.
fn check_valid_until(date: NaiveDate, today: NaiveDate) -> ApiResult<()> {
    if date < today
        || today
            .checked_add_days(Days::new(365))
            .is_some_and(|last| date > last)
    {
        return Err(invalid(
            "valid_until",
            "Pick a date from today up to a year ahead.",
        ));
    }
    Ok(())
}
impl QuotationDraft {
    fn total(&self, today: NaiveDate) -> ApiResult<i64> {
        check_valid_until(self.valid_until, today)?;
        check_text(&self.recipient.name, "name", 160, true)?;
        check_text(&self.recipient.phone, "phone", 40, false)?;
        check_text(&self.recipient.email, "email", 254, false)?;
        check_text(&self.recipient.location, "location", 300, false)?;
        self.offer.total()
    }
}

async fn detail(tx: &mut Tx, id: Uuid) -> ApiResult<QuotationDetail> {
    let (reference, lead_id) =
        sqlx::query_as("SELECT reference,lead_id FROM quotations WHERE id=$1")
            .bind(id)
            .fetch_one(&mut **tx)
            .await?;
    let revisions = sqlx::query_as(
        "SELECT revision, version, draft, total, issued_at
             FROM quotation_revisions
             WHERE quote_id=$1
             ORDER BY revision DESC",
    )
    .bind(id)
    .fetch_all(&mut **tx)
    .await?;
    Ok(QuotationDetail {
        id,
        reference,
        lead_id,
        revisions,
    })
}

async fn finish(mut tx: Tx, id: Uuid) -> ApiResult<Json<QuotationDetail>> {
    let out = detail(&mut tx, id).await?;
    tx.commit().await?;
    Ok(Json(out))
}

async fn lock(tx: &mut Tx, id: Uuid) -> ApiResult<()> {
    sqlx::query("SELECT id FROM quotations WHERE id=$1 FOR UPDATE")
        .bind(id)
        .fetch_one(&mut **tx)
        .await?;
    Ok(())
}

#[utoipa::path(
    get,
    path = "/orgs/{org_id}/admin/quotations",
    operation_id = "listQuotations",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("lead_id" = Option<Uuid>,Query), ("cursor" = Option<String>,Query), ("limit" = Option<i32>,Query)),
    responses(
        (status = 200, description = "List company quotations", body = QuotationPage, content_type = "application/json"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn list(
    State(s): State<AppState>,
    admin: Admin,
    ApiQuery(q): ApiQuery<ListQuery>,
) -> ApiResult<Json<QuotationPage>> {
    let page = Page::new(q.cursor.as_deref(), q.limit)?;
    let mut tx = admin.begin(&s.db).await?;
    let mut items: Vec<QuotationSummary> = sqlx::query_as(
        "SELECT q.id, q.reference, q.created_at, r.revision, r.total, r.issued_at IS NOT NULL AS issued, r.draft->'recipient'->>'name' AS recipient
             FROM quotations q
             CROSS JOIN LATERAL (
                 SELECT revision, total, draft, issued_at
                 FROM quotation_revisions
                 WHERE org_id=q.org_id AND quote_id=q.id
                 ORDER BY revision DESC LIMIT 1
             ) r
             WHERE ($1::uuid IS NULL OR q.lead_id=$1)
             AND ($2::timestamptz IS NULL OR (q.created_at, q.id)<($2, $3))
             ORDER BY q.created_at DESC, q.id DESC
             LIMIT $4",
    )
    .bind(q.lead_id)
    .bind(page.after_time())
    .bind(page.after_id())
    .bind(page.fetch())
    .fetch_all(&mut *tx)
    .await?;
    let page = page.finish(&mut items, |r| Cursor {
        created_at: r.created_at,
        id: r.id,
    });
    tx.commit().await?;
    Ok(Json(QuotationPage { items, page }))
}

#[utoipa::path(
    post,
    path = "/orgs/{org_id}/admin/quotations",
    operation_id = "createQuotation",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("Idempotency-Key" = Uuid,Header)),
    request_body = QuotationCreate,
    responses(
        (status = 201, description = "Create a linked or standalone quotation", body = QuotationDetail, content_type = "application/json"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn create(
    State(s): State<AppState>,
    admin: Admin,
    key: IdempotencyKey,
    ApiJson(req): ApiJson<QuotationCreate>,
) -> ApiResult<Response> {
    let request = format!("POST /api/v1/orgs/{}/admin/quotations", admin.org_id);
    if let Some(done) = idempotency::replay(&s.db, admin.user_id, key, &request).await? {
        return Ok(done);
    }
    let mut tx = admin.begin(&s.db).await?;
    let copied = if let Some(lead) = req.lead_id {
        Some(sqlx::query_as::<_,QuotationRecipient>(
        "SELECT name, phone, coalesce(email,'') AS email, concat_ws(', ', city, pin_code) AS location
             FROM leads
             WHERE id=$1 FOR KEY SHARE",
    ).bind(lead).fetch_one(&mut *tx).await?)
    } else {
        None
    };
    let recipient = req
        .recipient
        .or(copied)
        .ok_or_else(|| invalid("recipient", "Enter the recipient's name."))?;
    let draft = QuotationDraft {
        recipient,
        offer: req.offer,
        valid_until: req.valid_until,
    };
    let total = draft.total(india::date(Utc::now()))?;
    let id = Uuid::now_v7();
    let reference = counter::next(&mut tx, admin.org_id, "QT").await?;
    sqlx::query(
        "INSERT INTO quotations (org_id, id, reference, lead_id, created_by)
             VALUES($1, $2, $3, $4, $5)",
    )
    .bind(admin.org_id)
    .bind(id)
    .bind(reference)
    .bind(req.lead_id)
    .bind(admin.user_id)
    .execute(&mut *tx)
    .await?;
    sqlx::query(
        "INSERT INTO quotation_revisions(org_id, quote_id, revision, draft, total)
             VALUES($1, $2,1, $3, $4)",
    )
    .bind(admin.org_id)
    .bind(id)
    .bind(DbJson(draft))
    .bind(total)
    .execute(&mut *tx)
    .await?;
    // A retry racing this one waits here, then answers with this response.
    let body =
        serde_json::to_value(detail(&mut tx, id).await?).map_err(|_| ApiError::internal())?;
    let status = StatusCode::CREATED;
    if !idempotency::save(&mut tx, admin.user_id, key, &request, status, &body).await? {
        drop(tx);
        return idempotency::replay(&s.db, admin.user_id, key, &request)
            .await?
            .ok_or_else(ApiError::internal);
    }
    tx.commit().await?;
    Ok((status, Json(body)).into_response())
}

#[utoipa::path(
    get,
    path = "/orgs/{org_id}/admin/quotations/{quote_id}",
    operation_id = "getQuotation",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("quote_id" = Uuid,Path)),
    responses(
        (status = 200, description = "Read a quotation and its revisions", body = QuotationDetail, content_type = "application/json"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn get(
    State(s): State<AppState>,
    admin: Admin,
    ApiPath(p): ApiPath<QuotePath>,
) -> ApiResult<Json<QuotationDetail>> {
    finish(admin.begin(&s.db).await?, p.quote_id).await
}

#[utoipa::path(
    put,
    path = "/orgs/{org_id}/admin/quotations/{quote_id}",
    operation_id = "editQuotation",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("quote_id" = Uuid,Path)),
    request_body = QuotationEdit,
    responses(
        (status = 200, description = "Save a draft with its expected version", body = QuotationDetail, content_type = "application/json"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn edit(
    State(s): State<AppState>,
    admin: Admin,
    ApiPath(p): ApiPath<QuotePath>,
    ApiJson(req): ApiJson<QuotationEdit>,
) -> ApiResult<Json<QuotationDetail>> {
    let total = req.draft.total(india::date(Utc::now()))?;
    let mut tx = admin.begin(&s.db).await?;
    lock(&mut tx, p.quote_id).await?;
    let count = sqlx::query(
        "UPDATE quotation_revisions SET draft=$4, total=$5, version=version+1
             WHERE quote_id=$1 AND revision=$2 AND version=$3 AND issued_at IS NULL",
    )
    .bind(p.quote_id)
    .bind(req.revision)
    .bind(req.version)
    .bind(DbJson(req.draft))
    .bind(total)
    .execute(&mut *tx)
    .await?;
    if count.rows_affected() == 0 {
        return Err(conflict());
    }
    finish(tx, p.quote_id).await
}

#[utoipa::path(
    post,
    path = "/orgs/{org_id}/admin/quotations/{quote_id}/issue",
    operation_id = "issueQuotation",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("quote_id" = Uuid,Path)),
    request_body = QuotationVersion,
    responses(
        (status = 200, description = "Issue the saved draft", body = QuotationDetail, content_type = "application/json"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn issue(
    State(s): State<AppState>,
    admin: Admin,
    ApiPath(p): ApiPath<QuotePath>,
    ApiJson(req): ApiJson<QuotationVersion>,
) -> ApiResult<Json<QuotationDetail>> {
    let mut tx = admin.begin(&s.db).await?;
    lock(&mut tx, p.quote_id).await?;
    let quote = detail(&mut tx, p.quote_id).await?;
    let r = quote
        .revisions
        .iter()
        .find(|r| r.revision == req.revision)
        .ok_or_else(ApiError::not_found)?;
    if r.version != req.version {
        return Err(conflict());
    }
    if r.issued_at.is_none() {
        // A draft saved earlier may have run past its date since.
        if r.draft.valid_until < india::date(Utc::now()) {
            return Err(invalid(
                "valid_until",
                "Its validity date has passed. Edit the draft and pick a new date.",
            ));
        }
        let bytes = pdf::render(&s, &mut tx, admin.org_id, &quote.reference, r).await?;
        sqlx::query(
        "UPDATE quotation_revisions SET issued_at=now(),pdf=$3 WHERE quote_id=$1 AND revision=$2",
    ).bind(p.quote_id).bind(req.revision).bind(bytes).execute(&mut *tx).await?;
    }
    finish(tx, p.quote_id).await
}

#[utoipa::path(
    post,
    path = "/orgs/{org_id}/admin/quotations/{quote_id}/revise",
    operation_id = "reviseQuotation",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("quote_id" = Uuid,Path)),
    request_body = QuotationVersion,
    responses(
        (status = 200, description = "Copy an issued revision into a new draft", body = QuotationDetail, content_type = "application/json"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn revise(
    State(s): State<AppState>,
    admin: Admin,
    ApiPath(p): ApiPath<QuotePath>,
    ApiJson(req): ApiJson<QuotationVersion>,
) -> ApiResult<Json<QuotationDetail>> {
    let mut tx = admin.begin(&s.db).await?;
    lock(&mut tx, p.quote_id).await?;
    let count=sqlx::query(
        "INSERT INTO quotation_revisions(org_id, quote_id, revision, draft, total) SELECT org_id, quote_id, revision+1, draft, total
             FROM quotation_revisions
             WHERE quote_id=$1 AND revision=$2 AND version=$3 AND issued_at IS NOT NULL
             ON CONFLICT DO NOTHING",
    ).bind(p.quote_id).bind(req.revision).bind(req.version).execute(&mut *tx).await?;
    if count.rows_affected() == 0 {
        let replay: bool = sqlx::query_scalar(
            "SELECT EXISTS(SELECT 1
             FROM quotation_revisions r
             JOIN quotation_revisions n USING (org_id, quote_id)
             WHERE r.quote_id=$1 AND r.revision=$2 AND r.version=$3 AND n.revision=r.revision+1)",
        )
        .bind(p.quote_id)
        .bind(req.revision)
        .bind(req.version)
        .fetch_one(&mut *tx)
        .await?;
        if !replay {
            return Err(conflict());
        }
    }
    finish(tx, p.quote_id).await
}

#[utoipa::path(
    get,
    path = "/orgs/{org_id}/admin/quotations/{quote_id}/revisions/{revision}/pdf",
    operation_id = "downloadQuotation",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("quote_id" = Uuid,Path), ("revision" = i32,Path)),
    responses(
        (status = 200, description = "Download the issued PDF", body = Vec<u8>, content_type = "application/pdf"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn download(
    State(s): State<AppState>,
    admin: Admin,
    ApiPath(p): ApiPath<PdfPath>,
) -> ApiResult<Response> {
    let mut tx = admin.begin(&s.db).await?;
    let (reference, pdf): (String, Vec<u8>) = sqlx::query_as(
        "SELECT q.reference, r.pdf
             FROM quotation_revisions r
             JOIN quotations q ON q.org_id=r.org_id AND q.id=r.quote_id
             WHERE q.id=$1 AND revision=$2 AND issued_at IS NOT NULL",
    )
    .bind(p.quote_id)
    .bind(p.revision)
    .fetch_one(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok((
        [
            (header::CONTENT_TYPE, "application/pdf".to_string()),
            (
                header::CONTENT_DISPOSITION,
                format!("attachment; filename=\"{reference}-R{}.pdf\"", p.revision),
            ),
            (header::CACHE_CONTROL, "private, no-store".to_string()),
        ],
        pdf,
    )
        .into_response())
}

#[utoipa::path(
    delete,
    path = "/orgs/{org_id}/admin/quotations/{quote_id}",
    operation_id = "deleteQuotation",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("quote_id" = Uuid,Path)),
    responses(
        (status = 204, description = "Erase the quotation and its issued files"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn erase(
    State(s): State<AppState>,
    admin: Admin,
    ApiPath(p): ApiPath<QuotePath>,
) -> ApiResult<StatusCode> {
    let mut tx = admin.begin(&s.db).await?;
    sqlx::query("DELETE FROM quotations WHERE id=$1 RETURNING id")
        .bind(p.quote_id)
        .fetch_one(&mut *tx)
        .await?;
    tx.commit().await?;
    Ok(StatusCode::NO_CONTENT)
}

#[utoipa::path(
    get,
    path = "/orgs/{org_id}/admin/quotation-packages",
    operation_id = "listQuotationPackages",
    tag = "quotations",
    params(("org_id" = Uuid,Path)),
    responses(
        (status = 200, description = "List saved company packages", body = Vec<QuotationPackage>, content_type = "application/json"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn packages(
    State(s): State<AppState>,
    admin: Admin,
) -> ApiResult<Json<Vec<QuotationPackage>>> {
    let mut tx = admin.begin(&s.db).await?;
    let list = sqlx::query_as(
        "SELECT id,name,offer,version FROM quotation_packages ORDER BY lower(name),id",
    )
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(Json(list))
}

#[utoipa::path(
    put,
    path = "/orgs/{org_id}/admin/quotation-packages/{package_id}",
    operation_id = "saveQuotationPackage",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("package_id" = Uuid,Path)),
    request_body = QuotationPackageEdit,
    responses(
        (status = 200, description = "Create or edit a reusable package", body = QuotationPackage, content_type = "application/json"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn save_package(
    State(s): State<AppState>,
    admin: Admin,
    ApiPath(p): ApiPath<PackagePath>,
    ApiJson(req): ApiJson<QuotationPackageEdit>,
) -> ApiResult<Json<QuotationPackage>> {
    check_text(&req.name, "name", 100, true)?;
    req.offer.total()?;
    let mut tx = admin.begin(&s.db).await?;
    let sql = if req.version == 0 {
        "INSERT INTO quotation_packages(org_id, id, name, offer)
             VALUES($1, $2, $3, $4)
             ON CONFLICT DO NOTHING
             RETURNING id, name, offer, version"
    } else {
        "UPDATE quotation_packages SET name=$3, offer=$4, version=version+1
             WHERE org_id=$1 AND id=$2 AND version=$5
             RETURNING id, name, offer, version"
    };
    let mut q = sqlx::query_as(sql)
        .bind(admin.org_id)
        .bind(p.package_id)
        .bind(req.name.trim())
        .bind(DbJson(req.offer));
    if req.version != 0 {
        q = q.bind(req.version)
    }
    let result = q.fetch_optional(&mut *tx).await?.ok_or_else(conflict)?;
    tx.commit().await?;
    Ok(Json(result))
}

#[utoipa::path(
    delete,
    path = "/orgs/{org_id}/admin/quotation-packages/{package_id}",
    operation_id = "deleteQuotationPackage",
    tag = "quotations",
    params(("org_id" = Uuid,Path), ("package_id" = Uuid,Path)),
    responses(
        (status = 204, description = "Remove a package from the catalogue"),
        (status = "default", description = "Request failed", body = crate::error::Problem, content_type = "application/problem+json"),
    )
)]
async fn delete_package(
    State(s): State<AppState>,
    admin: Admin,
    ApiPath(p): ApiPath<PackagePath>,
) -> ApiResult<StatusCode> {
    let mut tx = admin.begin(&s.db).await?;
    sqlx::query("DELETE FROM quotation_packages WHERE id=$1 RETURNING id")
        .bind(p.package_id)
        .fetch_one(&mut *tx)
        .await?;
    tx.commit().await?;
    Ok(StatusCode::NO_CONTENT)
}
