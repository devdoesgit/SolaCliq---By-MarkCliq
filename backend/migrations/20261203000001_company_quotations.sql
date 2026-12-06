/*
    Company quotations (F25)
    --------------------------------------------------------------------
    - a quotation has a per-company reference (QT-0001) and, optionally,
      the lead it was written for
    - its revisions hold what the admin entered (recipient, items,
      subsidy, terms, validity) as JSON. An issued revision also holds
      its PDF, made once and never changed (docs/decisions.md)
    - packages: a company's saved items and terms to start a quotation
      from
    - deleting a lead deletes its quotations and their PDFs
      (docs/data-policy.md, "Company quotations")
    - company-scoped by row-level security
*/

-- For the composite foreign key below, so a quotation can only name a
-- lead of its own company.
ALTER TABLE leads ADD UNIQUE (org_id, id);

CREATE TABLE quotations (
    org_id      uuid         NOT NULL REFERENCES orgs (id),
    id          uuid         NOT NULL,
    reference   text         NOT NULL,
    lead_id     uuid,
    created_by  uuid         NOT NULL REFERENCES users (id),
    created_at  timestamptz  NOT NULL DEFAULT now(),
    PRIMARY KEY (org_id, id),
    UNIQUE (org_id, reference),
    FOREIGN KEY (org_id, lead_id) REFERENCES leads (org_id, id) ON DELETE CASCADE
);
CREATE INDEX quotations_list ON quotations (org_id, created_at DESC, id DESC);
CREATE INDEX quotations_lead ON quotations (org_id, lead_id, created_at DESC, id DESC);

CREATE TABLE quotation_revisions (
    org_id     uuid         NOT NULL,
    quote_id   uuid         NOT NULL,
    revision   integer      NOT NULL CHECK (revision > 0),
    -- Raised by each saved edit of a draft (optimistic locking).
    version    integer      NOT NULL DEFAULT 1,
    draft      jsonb        NOT NULL,
    -- Paise, the sum of the items.
    total      bigint       NOT NULL,
    issued_at  timestamptz,
    pdf        bytea,
    CHECK ((issued_at IS NULL) = (pdf IS NULL)),
    PRIMARY KEY (org_id, quote_id, revision),
    FOREIGN KEY (org_id, quote_id) REFERENCES quotations (org_id, id) ON DELETE CASCADE
);

CREATE TABLE quotation_packages (
    org_id   uuid     NOT NULL REFERENCES orgs (id),
    id       uuid     NOT NULL,
    name     text     NOT NULL,
    offer    jsonb    NOT NULL,
    version  integer  NOT NULL DEFAULT 1,
    PRIMARY KEY (org_id, id)
);

ALTER TABLE quotations ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotation_revisions ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotation_packages ENABLE ROW LEVEL SECURITY;
CREATE POLICY quotations_company ON quotations TO solacliq_app
    USING (org_id = app_org_id()) WITH CHECK (org_id = app_org_id());
CREATE POLICY quotation_revisions_company ON quotation_revisions TO solacliq_app
    USING (org_id = app_org_id()) WITH CHECK (org_id = app_org_id());
CREATE POLICY quotation_packages_company ON quotation_packages TO solacliq_app
    USING (org_id = app_org_id()) WITH CHECK (org_id = app_org_id());
