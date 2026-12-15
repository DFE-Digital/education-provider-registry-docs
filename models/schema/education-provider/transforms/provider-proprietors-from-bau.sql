-- Preserve reported names and source identity, without inferring a legal entity.
SELECT CONVERT(varchar(20),p.id) AS source_record_key,e.URN AS urn,
       LTRIM(RTRIM(p.name)) AS name,CAST(GETDATE() AS date) AS source_observed_date
FROM dbo.EstablishmentProprietors p JOIN dbo.Establishment e ON e.URN=p.urn
WHERE e.status_code IN ('1','2','3')
  AND NULLIF(LTRIM(RTRIM(p.name)),'') IS NOT NULL
  AND LOWER(LTRIM(RTRIM(p.name))) NOT IN ('obfuscated','unknown','not applicable','not recorded');
