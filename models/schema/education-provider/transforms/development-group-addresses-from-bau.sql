-- SQL Server. Current group address blocks for groups represented by the
-- development education provider selection. Group addresses are emitted once per
-- group and purpose, not once per linked education provider.
WITH group_scope AS (
    SELECT eg.id,
           MIN(CONVERT(integer, gl.urn)) AS scope_urn
    FROM dbo.EstablishmentGroup eg
    JOIN dbo.GroupLink gl ON gl.group_id = eg.id
    JOIN dbo.Establishment e ON e.URN = gl.urn
    WHERE eg.type_code IN ('01', '02', '05', '06', '08', '10', '11')
      AND eg.closedDate IS NULL
      AND e.status_code IN ('1', '2', '3')
      AND (gl.archived = 0 OR gl.archived IS NULL)
    GROUP BY eg.id
),
address_blocks AS (
    SELECT CONVERT(varchar(20), eg.id) AS group_uid,
           scope.scope_urn,
           address_block.source_address_block,
           address_block.address_purpose_code,
           NULLIF(LTRIM(RTRIM(address_block.address_line_1)), '') AS address_line_1,
           NULLIF(LTRIM(RTRIM(address_block.address_line_2)), '') AS address_line_2,
           NULLIF(LTRIM(RTRIM(address_block.address_line_3)), '') AS address_line_3,
           NULLIF(LTRIM(RTRIM(address_block.town)), '') AS address_town,
           CASE WHEN county.name IN ('Not recorded', 'Unknown') THEN NULL
                ELSE NULLIF(LTRIM(RTRIM(county.name)), '') END AS address_county,
           NULLIF(LTRIM(RTRIM(address_block.postcode)), '') AS address_postcode,
           NULLIF(LTRIM(RTRIM(address_block.county_code)), '') AS source_county_code
    FROM dbo.EstablishmentGroup eg
    JOIN group_scope scope ON scope.id = eg.id
    CROSS APPLY (VALUES
        ('primary', 'administrative', eg.GroupStreet, eg.GroupLocality, eg.GroupAddress3,
         eg.GroupTown, eg.GroupCounty_code, eg.GroupPostcode),
        ('contact', 'contact', eg.GroupContactStreet, eg.GroupContactLocality, eg.GroupContactAddress3,
         eg.GroupContactTown, eg.GroupContactCounty_code, eg.GroupContactPostcode)
    ) address_block(source_address_block, address_purpose_code, address_line_1, address_line_2,
                    address_line_3, town, county_code, postcode)
    LEFT JOIN dbo.County county
      ON county.code = address_block.county_code
     AND (county.archived = 0 OR county.archived IS NULL)
)
SELECT group_uid, scope_urn, source_address_block, address_purpose_code,
       address_line_1, address_line_2, address_line_3, address_town,
       address_county, address_postcode, source_county_code
FROM address_blocks
WHERE address_line_1 IS NOT NULL OR address_line_2 IS NOT NULL
   OR address_line_3 IS NOT NULL OR address_town IS NOT NULL
   OR address_county IS NOT NULL OR address_postcode IS NOT NULL;
