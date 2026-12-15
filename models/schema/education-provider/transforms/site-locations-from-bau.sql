-- One result set: the existing main site and each additional source location.
SELECT CONVERT(integer,e.URN) AS urn,'main' AS site_kind,
       CONVERT(varchar(30),e.URN) AS source_record_key,CAST(NULL AS integer) AS record_number,
       e.siteName AS site_name,e.Street AS address_line_1,e.Locality AS address_line_2,
       e.Address3 AS address_line_3,e.Town AS town,e.County_code AS county,e.Postcode AS postcode,
       NULLIF(LTRIM(RTRIM(CONVERT(varchar(30),e.UPRN))),'') AS uprn,e.Easting AS easting,e.Northing AS northing
FROM dbo.Establishment e WHERE e.status_code IN ('1','2','3')
UNION ALL
SELECT CONVERT(integer,e.URN),'additional',CONVERT(varchar(30),a.id),CONVERT(integer,a.record_number),
       a.siteName,a.street,a.locality,a.address3,a.town,a.county_code,a.postcode,
       NULLIF(LTRIM(RTRIM(a.uprn)),''),a.easting,a.northing
FROM dbo.EstablishmentAdditionalAddresses a JOIN dbo.Establishment e ON e.URN=a.urn
WHERE e.status_code IN ('1','2','3');
