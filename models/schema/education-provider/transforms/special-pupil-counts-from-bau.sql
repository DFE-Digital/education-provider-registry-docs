-- Statutory and non-statutory SEN counts are independent of SEN units and resources.
SELECT e.URN AS urn, i.SENstat AS with_statement_or_ehc_plan,
       i.SENnoStat AS without_statement_or_ehc_plan,
       CAST(i.CensusDate AS date) AS census_date
FROM dbo.Establishment e
JOIN dbo.IndependentSchools i ON i.URN=e.URN
WHERE e.status_code IN ('1','2','3');
