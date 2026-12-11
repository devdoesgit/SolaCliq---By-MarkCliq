-- A registration keeps its office submitter and, for a conversion, its source lead.
ALTER TABLE customers
    ADD COLUMN office_registrar_id uuid REFERENCES users (id) ON DELETE SET NULL,
    ADD COLUMN source_lead_id uuid,
    ADD CONSTRAINT customers_source_lead
        FOREIGN KEY (org_id, source_lead_id) REFERENCES leads (org_id, id)
        ON DELETE SET NULL (source_lead_id),
    ADD CONSTRAINT customers_one_per_lead UNIQUE (org_id, source_lead_id);
