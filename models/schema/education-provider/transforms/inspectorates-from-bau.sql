-- Complete dictionaries, including excluded values for mapping validation.
SELECT 'Overseas' AS category, code AS source_code, name, CAST(archived AS integer) AS archived
FROM dbo.InspectorateName
UNION ALL
SELECT 'Independent', code, name, CAST(archived AS integer)
FROM dbo.Inspectorate;
