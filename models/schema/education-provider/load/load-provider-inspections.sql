-- Reconcile complete source dictionaries and inspection details for loaded providers.
-- Both extracts load in one transaction. A broken source reference rolls it back.
BEGIN;
CREATE TEMP TABLE source_inspectorate (
    category text NOT NULL CHECK (category IN ('Overseas','Independent')),
    source_code text NOT NULL CHECK (btrim(source_code)<>''),
    name text NOT NULL CHECK (btrim(name)<>''),
    archived integer CHECK (archived IN (0,1)),
    PRIMARY KEY (category,source_code)
) ON COMMIT DROP;
\copy source_inspectorate FROM '__REFERENCE_PATH__' WITH (FORMAT csv, HEADER true, DELIMITER '|', NULL 'NULL')
CREATE TEMP TABLE source_inspection (
    urn integer PRIMARY KEY,
    provider_type_code text NOT NULL,
    category text NOT NULL,
    source_code text,
    report_url text,
    last_inspection_visit_date date,
    next_inspection_visit_date date
) ON COMMIT DROP;
\copy source_inspection FROM '__FIXTURE_PATH__' WITH (FORMAT csv, HEADER true, DELIMITER '|', NULL 'NULL')

DO $$ BEGIN
    IF EXISTS (SELECT 1 FROM source_inspectorate s
               WHERE NOT EXISTS (SELECT 1 FROM education_provider.inspectorate_category c
                                 WHERE c.code=lower(s.category))) THEN
        RAISE EXCEPTION 'Inspectorate category reference data must be seeded before inspection import';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM source_inspectorate WHERE category='Overseas')
       OR NOT EXISTS (SELECT 1 FROM source_inspectorate WHERE category='Independent') THEN
        RAISE EXCEPTION 'Both inspectorate dictionaries must be supplied';
    END IF;
    IF EXISTS (SELECT 1 FROM source_inspection s JOIN education_provider.provider p USING(urn)
               JOIN education_provider.provider_type t USING(provider_type_id)
               WHERE s.provider_type_code<>t.code OR
                     (s.provider_type_code='37' AND s.category<>'Overseas') OR
                     (s.provider_type_code IN ('08','10','11') AND s.category<>'Independent') OR
                     s.provider_type_code NOT IN ('08','10','11','37')) THEN
        RAISE EXCEPTION 'Inspection provider type or category mismatch';
    END IF;
    IF EXISTS (SELECT 1 FROM source_inspection s JOIN education_provider.provider p USING(urn)
               LEFT JOIN source_inspectorate r ON r.category=s.category AND r.source_code=s.source_code
               WHERE s.source_code IS NOT NULL AND r.source_code IS NULL) THEN
        RAISE EXCEPTION 'Inspection source code is missing from its BAU dictionary';
    END IF;
END $$;

CREATE TEMP TABLE included_inspectorate ON COMMIT DROP AS
SELECT s.*,c.inspectorate_category_id
FROM source_inspectorate s
JOIN education_provider.inspectorate_category c ON c.code=lower(s.category)
WHERE coalesce(s.archived,0)=0
  AND NOT (s.category='Overseas' AND s.source_code IN ('00','99'))
  AND NOT (s.category='Independent' AND s.source_code IN ('0','4'))
  AND lower(btrim(s.name)) NOT IN ('unknown','not applicable','not recorded');

-- Preserve identities on replay, including entries established previously by name.
UPDATE education_provider.inspectorate i SET source_code=s.source_code, name=s.name
FROM included_inspectorate s
WHERE i.inspectorate_category_id=s.inspectorate_category_id AND i.source_code IS NULL AND i.name=s.name
  AND NOT EXISTS (SELECT 1 FROM education_provider.inspectorate other
                  WHERE other.inspectorate_category_id=s.inspectorate_category_id AND other.source_code=s.source_code);
UPDATE education_provider.inspectorate i SET name=s.name
FROM included_inspectorate s WHERE i.inspectorate_category_id=s.inspectorate_category_id AND i.source_code=s.source_code;
INSERT INTO education_provider.inspectorate(inspectorate_category_id,source_code,name)
SELECT s.inspectorate_category_id,s.source_code,s.name FROM included_inspectorate s
WHERE NOT EXISTS (SELECT 1 FROM education_provider.inspectorate i
                  WHERE i.inspectorate_category_id=s.inspectorate_category_id AND i.source_code=s.source_code)
ORDER BY CASE s.category WHEN 'Overseas' THEN 0 ELSE 1 END,s.source_code;

CREATE TEMP TABLE resolved_inspection ON COMMIT DROP AS
SELECT p.provider_id,i.inspectorate_id,NULLIF(btrim(s.report_url),'') AS report_url,
       s.last_inspection_visit_date,s.next_inspection_visit_date
FROM source_inspection s JOIN education_provider.provider p USING(urn)
LEFT JOIN included_inspectorate r ON r.category=s.category AND r.source_code=s.source_code
LEFT JOIN education_provider.inspectorate i ON i.inspectorate_category_id=r.inspectorate_category_id AND i.source_code=r.source_code;

-- Remove cleared, missing and no-longer-applicable records; keep IDs for retained records.
DELETE FROM education_provider.provider_inspection pi
WHERE NOT EXISTS (SELECT 1 FROM resolved_inspection s WHERE s.provider_id=pi.provider_id
                   AND (s.inspectorate_id IS NOT NULL OR s.report_url IS NOT NULL
                        OR s.last_inspection_visit_date IS NOT NULL OR s.next_inspection_visit_date IS NOT NULL));
INSERT INTO education_provider.provider_inspection
    (provider_id,inspectorate_id,report_url,last_inspection_visit_date,next_inspection_visit_date)
SELECT provider_id,inspectorate_id,report_url,last_inspection_visit_date,next_inspection_visit_date
FROM resolved_inspection
WHERE inspectorate_id IS NOT NULL OR report_url IS NOT NULL
   OR last_inspection_visit_date IS NOT NULL OR next_inspection_visit_date IS NOT NULL
ON CONFLICT(provider_id) DO UPDATE SET
    inspectorate_id=excluded.inspectorate_id,report_url=excluded.report_url,
    last_inspection_visit_date=excluded.last_inspection_visit_date,
    next_inspection_visit_date=excluded.next_inspection_visit_date;

DELETE FROM education_provider.inspectorate i
WHERE NOT EXISTS (SELECT 1 FROM included_inspectorate s WHERE s.inspectorate_category_id=i.inspectorate_category_id AND s.source_code=i.source_code)
  AND NOT EXISTS (SELECT 1 FROM education_provider.provider_inspection pi WHERE pi.inspectorate_id=i.inspectorate_id);
COMMIT;
