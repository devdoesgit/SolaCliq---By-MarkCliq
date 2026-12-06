/*
    A quotation's PDF, made when a revision is issued
    --------------------------------------------------------------------
    - drawn by `render.py` (Python, Cairo and Pango, installed in the
      API's image), so any Indian script prints with the Noto fonts.
      It gets the data as JSON on stdin and writes the PDF to stdout;
      customer text is set as plain text, never as markup
    - the company's name, address, GSTIN, phone and logo are read here,
      at issue, and drawn into the PDF: later changes don't alter it
    - at most 3 at once (503 beyond), 12 seconds each, then killed
*/
use super::QuotationRevision;
use crate::{
    AppState,
    error::{ApiError, ApiResult},
    scope::Tx,
};
use base64::{Engine, engine::general_purpose::STANDARD};
use chrono::Utc;
use serde_json::json;
use std::{process::Stdio, time::Duration};
use tokio::{io::AsyncWriteExt, process::Command, sync::Semaphore};
use uuid::Uuid;

static RENDERS: Semaphore = Semaphore::const_new(3);

#[derive(sqlx::FromRow)]
struct Company {
    name: String,
    phone: String,
    gstin: String,
    logo_key: Option<String>,
    address_line_1: String,
    address_line_2: Option<String>,
    city: String,
    state: String,
    pin_code: String,
}

impl Company {
    // "Line 1, Line 2, City, State 160055"
    fn address(&self) -> String {
        let state = format!("{} {}", self.state, self.pin_code);
        [
            Some(self.address_line_1.as_str()),
            self.address_line_2.as_deref(),
            Some(self.city.as_str()),
            Some(state.as_str()),
        ]
        .into_iter()
        .flatten()
        .map(str::trim)
        .filter(|part| !part.is_empty())
        .collect::<Vec<_>>()
        .join(", ")
    }
}

pub(super) async fn render(
    s: &AppState,
    tx: &mut Tx,
    org: Uuid,
    reference: &str,
    revision: &QuotationRevision,
) -> ApiResult<Vec<u8>> {
    let _slot = RENDERS.try_acquire().map_err(|_| ApiError::busy())?;
    let company: Company = sqlx::query_as(
        "SELECT name, phone, gstin, logo_key, address_line_1, address_line_2, city, state, pin_code
         FROM orgs WHERE id = $1",
    )
    .bind(org)
    .fetch_one(&mut **tx)
    .await?;
    let logo = if let Some(key) = &company.logo_key {
        let bytes = s
            .storage
            .as_ref()
            .ok_or_else(ApiError::busy)?
            .read_logo(org, key)
            .await
            .map_err(|_| ApiError::busy())?;
        Some(STANDARD.encode(bytes))
    } else {
        None
    };
    let input = serde_json::to_vec(&json!({
        "name": company.name,
        "address": company.address(),
        "phone": company.phone,
        "gstin": company.gstin,
        "logo": logo,
        "reference": reference,
        "revision": revision,
        "date": crate::india::date(Utc::now()),
    }))
    .map_err(|_| ApiError::internal())?;
    let mut child = Command::new("/usr/bin/python3")
        .args(["-I", "-c", include_str!("render.py")])
        // The image is read-only: the font cache goes to /tmp (a tmpfs).
        .env("XDG_CACHE_HOME", std::env::temp_dir())
        .kill_on_drop(true)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .map_err(|e| {
            tracing::error!(error = %e, "quotation PDF renderer unavailable");
            ApiError::internal()
        })?;
    let mut stdin = child.stdin.take().ok_or_else(ApiError::internal)?;
    stdin
        .write_all(&input)
        .await
        .map_err(|_| ApiError::internal())?;
    drop(stdin);
    let output = tokio::time::timeout(Duration::from_secs(12), child.wait_with_output())
        .await
        .map_err(|_| ApiError::busy())?
        .map_err(|_| ApiError::internal())?;
    if !output.status.success() || !output.stdout.starts_with(b"%PDF-") {
        tracing::error!(status = ?output.status, "quotation PDF rendering failed");
        return Err(ApiError::internal());
    }
    Ok(output.stdout)
}
