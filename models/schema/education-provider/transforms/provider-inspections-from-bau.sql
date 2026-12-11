-- Current records for the four applicable detailed provider types.
-- Report and visit dates belong to the British schools overseas fields.
SELECT e.URN AS urn, e.type_code AS provider_type_code,
       CASE WHEN e.type_code='37' THEN 'Overseas' ELSE 'Independent' END AS category,
       NULLIF(LTRIM(RTRIM(CASE WHEN e.type_code='37' THEN e.inspectorateName_code
                             ELSE independent_school.inspectorate_code END)), '') AS source_code,
       CASE WHEN e.type_code='37' THEN NULLIF(LTRIM(RTRIM(e.inspectorateReport)), '') END AS report_url,
       CASE WHEN e.type_code='37' THEN CAST(e.lastInspectionVisit AS date) END AS last_inspection_visit_date,
       CASE WHEN e.type_code='37' THEN CAST(e.nextInspectionVisit AS date) END AS next_inspection_visit_date
FROM dbo.Establishment e
LEFT JOIN dbo.IndependentSchools independent_school ON independent_school.URN=e.URN
WHERE e.type_code IN ('08','10','11','37') AND e.status_code IN ('1','2','3');
