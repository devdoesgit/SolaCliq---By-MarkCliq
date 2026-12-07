/*
    Each company's own list of stages, and each project's copy (F19,
    2026-12-07)
    --------------------------------------------------------------------
    - a company has 1 to 20 stages; no rows still means the 7 standard
      ones. A company that renamed some stages gets the rest filled in,
      so its rows are always its whole list
    - `orgs.stages_version` goes up by one on each save of the list
    - `customer_stages` is a project's copy, taken at KYC approval;
      `customers.stage_count` is its count and `customers.stages_version`
      the company list it came from
    - every customer already approved (or with a stage, even one approved
      before stages were stored) gets a copy of its company's current
      list now, so running projects carry on exactly as before
*/

ALTER TABLE org_stages DROP CONSTRAINT org_stages_position_check;
ALTER TABLE org_stages ADD CONSTRAINT org_stages_position_check CHECK (position BETWEEN 1 AND 20);

ALTER TABLE orgs ADD COLUMN stages_version integer NOT NULL DEFAULT 0;
ALTER TABLE customers ADD COLUMN stages_version integer;

-- Companies that renamed some stages: the others, with their standard
-- names (`stages::DEFAULT`).
INSERT INTO org_stages (org_id, position, name, updated_by)
SELECT o.org_id, s.position, s.name, o.updated_by
FROM (SELECT DISTINCT ON (org_id) org_id, updated_by FROM org_stages ORDER BY org_id, updated_at DESC) o
CROSS JOIN (VALUES (1::smallint, 'Site survey'), (2, 'Structure'), (3, 'Panel installation'),
            (4, 'Wiring and inverter'), (5, 'Earthing'), (6, 'Net meter'), (7, 'Handover'))
    AS s(position, name)
ON CONFLICT (org_id, position) DO NOTHING;

CREATE TABLE customer_stages (
    org_id       uuid      NOT NULL,
    customer_id  uuid      NOT NULL,
    -- From 1.
    position     smallint  NOT NULL CHECK (position BETWEEN 1 AND 20),
    name         text      NOT NULL CHECK (char_length(name) BETWEEN 1 AND 40),
    checklist    text[]    NOT NULL DEFAULT '{}',
    photos       text[]    NOT NULL DEFAULT '{}',

    PRIMARY KEY (customer_id, position),
    FOREIGN KEY (org_id, customer_id) REFERENCES customers (org_id, id) ON DELETE CASCADE
);

ALTER TABLE customer_stages ENABLE ROW LEVEL SECURITY;
CREATE POLICY customer_stages_company ON customer_stages TO solacliq_app
    USING (org_id = app_org_id()) WITH CHECK (org_id = app_org_id());

-- Running projects: a copy of their company's list as it is today.
INSERT INTO customer_stages (org_id, customer_id, position, name, checklist, photos)
SELECT c.org_id, c.id, os.position, os.name, os.checklist, os.photos
FROM customers c JOIN org_stages os ON os.org_id = c.org_id
WHERE (c.kyc_status = 'approved' OR c.stage_index IS NOT NULL);

INSERT INTO customer_stages (org_id, customer_id, position, name)
SELECT c.org_id, c.id, s.position, s.name
FROM customers c CROSS JOIN (VALUES (1::smallint, 'Site survey'), (2, 'Structure'), (3, 'Panel installation'),
            (4, 'Wiring and inverter'), (5, 'Earthing'), (6, 'Net meter'), (7, 'Handover'))
    AS s(position, name)
WHERE (c.kyc_status = 'approved' OR c.stage_index IS NOT NULL)
  AND NOT EXISTS (SELECT 1 FROM org_stages os WHERE os.org_id = c.org_id);

UPDATE customers SET stage_count = 7, stages_version = 0
WHERE kyc_status = 'approved' OR stage_index IS NOT NULL;
