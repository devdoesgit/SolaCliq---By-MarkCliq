/*
    Company quotations (F25), end to end through the router with the
    restricted company database role
*/
mod common;
use axum::http::StatusCode;
use chrono::{Days, Utc};
use common::{call, call_with, member, org};
use serde_json::{Value, json};
use sqlx::PgPool;
use uuid::Uuid;

// A day from today in India, as the API reads `valid_until`.
fn in_days(days: i64) -> String {
    let today = backend::india::date(Utc::now());
    let day = if days >= 0 {
        today.checked_add_days(Days::new(days as u64))
    } else {
        today.checked_sub_days(Days::new(days.unsigned_abs()))
    };
    day.unwrap().to_string()
}

fn draft() -> Value {
    json!({
        "recipient": {"name": "Ritu Shah", "phone": "", "email": "", "location": "Surat"},
        "valid_until": in_days(30),
        "offer": {
            "items": [{"description": "Panels and installation", "quantity": 3, "unit_price": 5000123}],
            "terms": "Installation included.",
            "subsidy": 3000000,
        },
    })
}

#[sqlx::test]
async fn standalone_retries_access_revision_history_and_pdf(db: PgPool) {
    let a = org(&db, "Sun A", "active").await;
    let b = org(&db, "Sun B", "active").await;
    let admin = member(&db, a, "quotes@example.com", "org_admin", None).await;
    let agent = member(&db, a, "sales@example.com", "agent", Some("commission")).await;
    let other = member(&db, b, "other@example.com", "org_admin", None).await;
    let root = format!("/api/v1/orgs/{a}/admin/quotations");
    let key = Uuid::now_v7().to_string();
    let headers = [("Idempotency-Key", key.as_str())];
    let create = || call_with(&db, "POST", &root, &admin, Some(draft()), &headers);
    let (first, retry) = tokio::join!(create(), create());
    assert_eq!(first.status, StatusCode::CREATED, "{}", first.body);
    assert_eq!(first.body, retry.body);
    assert_eq!(first.body["reference"], "QT-0001");
    let id = first.body["id"].as_str().unwrap().to_owned();
    assert_eq!(first.body["revisions"][0]["total"], 15000369);
    let url = format!("{root}/{id}");
    assert_eq!(
        call(&db, "GET", &url, &agent, None).await.status,
        StatusCode::FORBIDDEN
    );
    assert_eq!(
        call(
            &db,
            "GET",
            &url.replace(&a.to_string(), &b.to_string()),
            &other,
            None
        )
        .await
        .status,
        StatusCode::NOT_FOUND
    );
    let version = json!({"revision":1,"version":1});
    // A missing company logo must leave the draft issuable on retry.
    sqlx::query("UPDATE orgs SET logo_key=$2 WHERE id=$1")
        .bind(a)
        .bind(format!("orgs/{a}/logo/missing"))
        .execute(&db)
        .await
        .unwrap();
    let failed = call(
        &db,
        "POST",
        &format!("{url}/issue"),
        &admin,
        Some(version.clone()),
    )
    .await;
    assert_eq!(failed.status, StatusCode::SERVICE_UNAVAILABLE);
    let pending = call(&db, "GET", &url, &admin, None).await;
    assert!(pending.body["revisions"][0]["issued_at"].is_null());
    sqlx::query("UPDATE orgs SET logo_key=NULL WHERE id=$1")
        .bind(a)
        .execute(&db)
        .await
        .unwrap();
    let issued = call(
        &db,
        "POST",
        &format!("{url}/issue"),
        &admin,
        Some(version.clone()),
    )
    .await;
    assert_eq!(issued.status, StatusCode::OK, "{}", issued.body);
    let file = format!("{url}/revisions/1/pdf");
    let pdf = call(&db, "GET", &file, &admin, None).await;
    assert!(pdf.text.starts_with("%PDF-"));
    assert_eq!(pdf.headers["content-type"], "application/pdf");
    // Later branding changes cannot alter a download or a retried issue.
    sqlx::query("UPDATE orgs SET name='Renamed company',logo_key=$2 WHERE id=$1")
        .bind(a)
        .bind(format!("orgs/{a}/logo/replacement"))
        .execute(&db)
        .await
        .unwrap();
    let replay = call(
        &db,
        "POST",
        &format!("{url}/issue"),
        &admin,
        Some(version.clone()),
    )
    .await;
    assert_eq!(replay.status, StatusCode::OK);
    let edit = json!({"draft":draft(),"revision":1,"version":1});
    assert_eq!(
        call(&db, "PUT", &url, &admin, Some(edit)).await.status,
        StatusCode::CONFLICT
    );
    for _ in 0..2 {
        let copy = call(
            &db,
            "POST",
            &format!("{url}/revise"),
            &admin,
            Some(version.clone()),
        )
        .await;
        assert_eq!(copy.body["revisions"].as_array().unwrap().len(), 2);
    }
    let edit = json!({"draft":draft(),"revision":2,"version":1});
    assert_eq!(
        call(&db, "PUT", &url, &admin, Some(edit.clone()))
            .await
            .status,
        StatusCode::OK
    );
    assert_eq!(
        call(&db, "PUT", &url, &admin, Some(edit)).await.status,
        StatusCode::CONFLICT
    );
    assert_eq!(call(&db, "GET", &file, &admin, None).await.text, pdf.text);
    let counts:(i64,i64,i64,i64)=sqlx::query_as("SELECT (SELECT count(*) FROM leads),(SELECT count(*) FROM customers),(SELECT count(*) FROM installs),(SELECT count(*) FROM install_payments)").fetch_one(&db).await.unwrap();
    assert_eq!(counts, (0, 0, 0, 0));
}

#[sqlx::test]
async fn linked_quotes_copy_contact_and_packages_do_not_change_quotes(db: PgPool) {
    let a = org(&db, "Sun A", "active").await;
    let b = org(&db, "Sun B", "active").await;
    let admin = member(&db, a, "owner@example.com", "org_admin", None).await;
    let other = member(&db, b, "other@example.com", "org_admin", None).await;
    let root = format!("/api/v1/orgs/{a}/admin");
    let lead = Uuid::now_v7();
    sqlx::query("INSERT INTO leads(org_id,id,name,phone,city,source) VALUES($1,$2,'Riya','9876543210','Pune','Website')").bind(a).bind(lead).execute(&db).await.unwrap();
    let mut body = draft();
    body.as_object_mut().unwrap().remove("recipient");
    body["lead_id"] = json!(lead);
    let key_id = Uuid::now_v7().to_string();
    let key = [("Idempotency-Key", key_id.as_str())];
    let quotes = format!("{root}/quotations");
    let cross = quotes.replace(&a.to_string(), &b.to_string());
    assert_eq!(
        call_with(&db, "POST", &cross, &other, Some(body.clone()), &key)
            .await
            .status,
        StatusCode::NOT_FOUND
    );
    let out = call_with(&db, "POST", &quotes, &admin, Some(body), &key).await;
    assert_eq!(out.status, StatusCode::CREATED, "{}", out.body);
    let id = out.body["id"].as_str().unwrap().to_owned();
    assert_eq!(
        out.body["revisions"][0]["draft"]["recipient"]["name"],
        "Riya"
    );
    assert_eq!(
        call(
            &db,
            "GET",
            &format!("{quotes}?lead_id={lead}"),
            &admin,
            None
        )
        .await
        .body["items"][0]["id"],
        id
    );
    let pkg = format!("{root}/quotation-packages/{}", Uuid::now_v7());
    let mut pack = json!({"name":"Home kit","offer":draft()["offer"],"version":0});
    assert_eq!(
        call(&db, "PUT", &pkg, &admin, Some(pack.clone()))
            .await
            .status,
        StatusCode::OK
    );
    pack["version"] = json!(1);
    pack["offer"]["subsidy"] = json!(0);
    assert_eq!(
        call(&db, "PUT", &pkg, &admin, Some(pack)).await.status,
        StatusCode::OK
    );
    assert_eq!(
        call(&db, "DELETE", &pkg, &admin, None).await.status,
        StatusCode::NO_CONTENT
    );
    assert_eq!(
        call(&db, "GET", &format!("{quotes}/{id}"), &admin, None)
            .await
            .body["revisions"][0]["draft"]["offer"]["subsidy"],
        3000000
    );
    assert_eq!(
        call(
            &db,
            "DELETE",
            &format!("/api/v1/orgs/{a}/leads/{lead}"),
            &admin,
            None
        )
        .await
        .status,
        StatusCode::NO_CONTENT
    );
    assert_eq!(
        call(&db, "GET", &format!("{quotes}/{id}"), &admin, None)
            .await
            .status,
        StatusCode::NOT_FOUND
    );
}

// A quotation is valid from today up to a year ahead, checked again at issue.
#[sqlx::test]
async fn the_validity_date_is_from_today_up_to_a_year(db: PgPool) {
    let a = org(&db, "Sun A", "active").await;
    let admin = member(&db, a, "quotes@example.com", "org_admin", None).await;
    let root = format!("/api/v1/orgs/{a}/admin/quotations");
    let create = |valid_until: String| {
        let mut body = draft();
        body["valid_until"] = json!(valid_until);
        let key = Uuid::now_v7().to_string();
        let db = db.clone();
        let root = root.clone();
        let admin = admin.clone();
        async move {
            call_with(
                &db,
                "POST",
                &root,
                &admin,
                Some(body),
                &[("Idempotency-Key", key.as_str())],
            )
            .await
        }
    };
    for (days, ok) in [(-1, false), (0, true), (365, true), (366, false)] {
        let res = create(in_days(days)).await;
        if ok {
            assert_eq!(res.status, StatusCode::CREATED, "{days}: {}", res.body);
        } else {
            assert_eq!(res.status, StatusCode::UNPROCESSABLE_ENTITY, "{days}");
            assert_eq!(
                res.body["errors"][0]["field"], "valid_until",
                "{}",
                res.body
            );
        }
    }

    // A draft whose date has passed since it was saved can't be issued.
    let res = create(in_days(10)).await;
    let id = res.body["id"].as_str().unwrap().to_owned();
    sqlx::query(
        "UPDATE quotation_revisions SET draft = jsonb_set(draft, '{valid_until}', to_jsonb($2::text))
         WHERE quote_id = $1",
    )
    .bind(Uuid::parse_str(&id).unwrap())
    .bind(in_days(-1))
    .execute(&db)
    .await
    .unwrap();
    let issue = call(
        &db,
        "POST",
        &format!("{root}/{id}/issue"),
        &admin,
        Some(json!({"revision": 1, "version": 1})),
    )
    .await;
    assert_eq!(
        issue.status,
        StatusCode::UNPROCESSABLE_ENTITY,
        "{}",
        issue.body
    );
    assert_eq!(issue.body["errors"][0]["field"], "valid_until");
}
