BEGIN;
CREATE TEMP TABLE source_special_pupil_counts (
    urn integer PRIMARY KEY,
    with_statement_or_ehc_plan integer CHECK (with_statement_or_ehc_plan >= 0),
    without_statement_or_ehc_plan integer CHECK (without_statement_or_ehc_plan >= 0),
    census_date date
) ON COMMIT DROP;
\copy source_special_pupil_counts FROM '__FIXTURE_PATH__' WITH (FORMAT csv, HEADER true, DELIMITER '|', NULL 'NULL')

INSERT INTO education_provider.capacity_and_pupil_measures
    (provider_id,special_pupils_with_statement_or_ehc_plan,special_pupils_without_statement_or_ehc_plan,special_pupil_census_date)
SELECT p.provider_id,s.with_statement_or_ehc_plan,s.without_statement_or_ehc_plan,s.census_date
FROM source_special_pupil_counts s JOIN education_provider.provider p USING(urn)
WHERE s.with_statement_or_ehc_plan IS NOT NULL OR s.without_statement_or_ehc_plan IS NOT NULL
ON CONFLICT(provider_id) DO UPDATE SET
    special_pupils_with_statement_or_ehc_plan=excluded.special_pupils_with_statement_or_ehc_plan,
    special_pupils_without_statement_or_ehc_plan=excluded.special_pupils_without_statement_or_ehc_plan,
    special_pupil_census_date=excluded.special_pupil_census_date;

-- Clear source removals without overwriting general pupil counts or their census date.
DELETE FROM education_provider.capacity_and_pupil_measures m
WHERE m.school_capacity IS NULL AND m.pupil_count IS NULL AND m.free_school_meal_measure IS NULL
  AND NOT EXISTS (SELECT 1 FROM source_special_pupil_counts s JOIN education_provider.provider p USING(urn)
                  WHERE p.provider_id=m.provider_id AND
                    (s.with_statement_or_ehc_plan IS NOT NULL OR s.without_statement_or_ehc_plan IS NOT NULL));
UPDATE education_provider.capacity_and_pupil_measures m SET
    special_pupils_with_statement_or_ehc_plan=NULL,
    special_pupils_without_statement_or_ehc_plan=NULL,special_pupil_census_date=NULL
WHERE NOT EXISTS (SELECT 1 FROM source_special_pupil_counts s JOIN education_provider.provider p USING(urn)
                  WHERE p.provider_id=m.provider_id AND
                    (s.with_statement_or_ehc_plan IS NOT NULL OR s.without_statement_or_ehc_plan IS NOT NULL));
COMMIT;
