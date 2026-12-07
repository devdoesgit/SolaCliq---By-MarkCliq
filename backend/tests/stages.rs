//! Each company's install stages (F19): its admin saves the whole list
//! (1 to 20 stages); every member reads it; other companies never do.
//! How a project keeps its own copy is in `admin_site.rs`.

mod common;

use axum::http::StatusCode;
use common::{call, member, org};
use serde_json::{Value, json};
use sqlx::PgPool;
use uuid::Uuid;

async fn list(db: &PgPool, org: Uuid, token: &str) -> Value {
    let res = call(
        db,
        "GET",
        &format!("/api/v1/orgs/{org}/stages"),
        token,
        None,
    )
    .await;
    assert_eq!(res.status, StatusCode::OK, "{}", res.body);
    res.body
}

async fn stages(db: &PgPool, org: Uuid, token: &str) -> Vec<Value> {
    list(db, org, token).await["stages"]
        .as_array()
        .unwrap()
        .clone()
}

fn stage(name: &str) -> Value {
    json!({"name": name, "checklist": [], "photos": []})
}

fn names(n: usize) -> Vec<Value> {
    (1..=n).map(|i| stage(&format!("Step {i}"))).collect()
}

async fn save(
    db: &PgPool,
    org: Uuid,
    token: &str,
    stages: Vec<Value>,
    version: i64,
) -> common::Res {
    call(
        db,
        "PUT",
        &format!("/api/v1/orgs/{org}/admin/stages"),
        token,
        Some(json!({"stages": stages, "version": version})),
    )
    .await
}

#[sqlx::test]
async fn a_new_company_has_the_standard_seven(db: PgPool) {
    let a = org(&db, "Arka Solar", "active").await;
    let worker = member(&db, a, "w@example.com", "worker", None).await;
    assert_eq!(list(&db, a, &worker).await["version"], 0);
    let list = stages(&db, a, &worker).await;
    assert_eq!(list.len(), 7);
    assert_eq!(
        list[0],
        json!({"index": 1, "name": "Site survey", "checklist": [], "photos": []})
    );
    assert_eq!(list[6]["name"], "Handover");
}

#[sqlx::test]
async fn the_admin_saves_a_longer_list_and_everyone_sees_it(db: PgPool) {
    let a = org(&db, "Arka Solar", "active").await;
    let admin = member(&db, a, "admin@example.com", "org_admin", None).await;
    let agent = member(&db, a, "agent@example.com", "agent", Some("commission")).await;

    let mut ten = names(10);
    ten[1] = json!({
        "name": "  Mounting ",
        "checklist": ["Rails level", "", "Rails level", "Torque checked"],
        "photos": ["Rails", "Clamps"],
    });
    let res = save(&db, a, &admin, ten, 0).await;
    assert_eq!(res.status, StatusCode::OK, "{}", res.body);
    assert_eq!(res.body["version"], 1);
    assert_eq!(
        res.body["stages"][1],
        json!({
            "index": 2, "name": "Mounting",
            "checklist": ["Rails level", "Torque checked"], "photos": ["Rails", "Clamps"],
        })
    );

    // The agent reads the same; the settings carry the names.
    let seen = stages(&db, a, &agent).await;
    assert_eq!(seen.len(), 10);
    assert_eq!(
        seen[9],
        json!({"index": 10, "name": "Step 10", "checklist": [], "photos": []})
    );
    let settings = call(
        &db,
        "GET",
        &format!("/api/v1/orgs/{a}/admin/settings"),
        &admin,
        None,
    )
    .await;
    assert_eq!(settings.body["stages"].as_array().unwrap().len(), 10);
    assert_eq!(settings.body["stages"][1], "Mounting");

    // Shorter again: the stages past it are gone.
    let res = save(&db, a, &admin, names(3), 1).await;
    assert_eq!(res.status, StatusCode::OK, "{}", res.body);
    assert_eq!(stages(&db, a, &agent).await.len(), 3);
    assert_eq!(list(&db, a, &agent).await["version"], 2);
}

#[sqlx::test]
async fn a_save_from_an_older_list_is_refused(db: PgPool) {
    let a = org(&db, "Arka Solar", "active").await;
    let admin = member(&db, a, "admin@example.com", "org_admin", None).await;
    assert_eq!(
        save(&db, a, &admin, names(8), 0).await.status,
        StatusCode::OK
    );
    // A second tab, opened before that save.
    let res = save(&db, a, &admin, names(5), 0).await;
    assert_eq!(res.status, StatusCode::CONFLICT, "{}", res.body);
    assert_eq!(res.body["code"], "stages.changed");
    assert_eq!(stages(&db, a, &admin).await.len(), 8);
}

#[sqlx::test]
async fn the_old_one_stage_save_asks_for_a_reload(db: PgPool) {
    let a = org(&db, "Arka Solar", "active").await;
    let admin = member(&db, a, "admin@example.com", "org_admin", None).await;
    let res = call(
        &db,
        "PUT",
        &format!("/api/v1/orgs/{a}/admin/stages/2"),
        &admin,
        Some(stage("Mounting")),
    )
    .await;
    assert_eq!(res.status, StatusCode::CONFLICT, "{}", res.body);
    assert_eq!(res.body["code"], "stages.reload");
    assert_eq!(stages(&db, a, &admin).await[1]["name"], "Structure");
}

#[sqlx::test]
async fn one_companys_stages_stay_its_own(db: PgPool) {
    let a = org(&db, "Arka Solar", "active").await;
    let b = org(&db, "Bright Solar", "active").await;
    let admin_a = member(&db, a, "a@example.com", "org_admin", None).await;
    let admin_b = member(&db, b, "b@example.com", "org_admin", None).await;
    assert_eq!(
        save(&db, a, &admin_a, vec![stage("Visit")], 0).await.status,
        StatusCode::OK
    );
    assert_eq!(stages(&db, b, &admin_b).await.len(), 7);
    assert_eq!(list(&db, b, &admin_b).await["version"], 0);
    // B's admin can't read or change A's.
    let res = call(
        &db,
        "GET",
        &format!("/api/v1/orgs/{a}/stages"),
        &admin_b,
        None,
    )
    .await;
    assert_eq!(res.status, StatusCode::FORBIDDEN);
    let res = save(&db, a, &admin_b, vec![stage("Mine")], 1).await;
    assert_eq!(res.status, StatusCode::FORBIDDEN);
    assert_eq!(stages(&db, a, &admin_a).await[0]["name"], "Visit");
}

#[sqlx::test]
async fn only_the_admin_saves_and_only_within_the_rules(db: PgPool) {
    let a = org(&db, "Arka Solar", "active").await;
    let admin = member(&db, a, "admin@example.com", "org_admin", None).await;
    let worker = member(&db, a, "w@example.com", "worker", None).await;

    assert_eq!(
        save(&db, a, &worker, names(3), 0).await.status,
        StatusCode::FORBIDDEN
    );

    // 1 and 20 stages are allowed; none and 21 aren't.
    for (n, field) in [(0, "stages"), (21, "stages")] {
        let res = save(&db, a, &admin, names(n), 0).await;
        assert_eq!(res.status, StatusCode::UNPROCESSABLE_ENTITY, "{n}");
        assert_eq!(res.body["errors"][0]["field"], field, "{}", res.body);
    }

    let mut version = 0;
    for (body, field) in [
        (stage("  "), "stages[1].name"),
        (stage(&"x".repeat(41)), "stages[1].name"),
        (
            json!({"name": "Visit", "checklist": vec!["Same"; 21], "photos": []}),
            "",
        ),
        (
            json!({"name": "Visit", "checklist": ["x".repeat(121)], "photos": []}),
            "stages[1].checklist",
        ),
        (
            json!({"name": "Visit", "checklist": (0..21).map(|i| format!("Check {i}")).collect::<Vec<_>>(), "photos": []}),
            "stages[1].checklist",
        ),
        (
            json!({"name": "Visit", "checklist": [], "photos": (0..9).map(|i| format!("Photo {i}")).collect::<Vec<_>>()}),
            "stages[1].photos",
        ),
    ] {
        let res = save(&db, a, &admin, vec![stage("First"), body.clone()], version).await;
        if field.is_empty() {
            // 21 items, all the same: kept once, so allowed.
            assert_eq!(res.status, StatusCode::OK, "{body}");
            version += 1;
            continue;
        }
        assert_eq!(res.status, StatusCode::UNPROCESSABLE_ENTITY, "{body}");
        assert_eq!(res.body["errors"][0]["field"], field, "{}", res.body);
    }

    for n in [1, 20] {
        let res = save(&db, a, &admin, names(n), version).await;
        assert_eq!(res.status, StatusCode::OK, "{n}: {}", res.body);
        version += 1;
        assert_eq!(stages(&db, a, &worker).await.len(), n);
    }
}
