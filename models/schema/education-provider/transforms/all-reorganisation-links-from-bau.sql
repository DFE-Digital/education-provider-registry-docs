-- Complete source evidence. Keep archive flags and unsupported codes for accounting.
SELECT CONVERT(integer,l.id) AS source_link_id,CONVERT(integer,l.URN) AS urn,
       CONVERT(integer,l.linkURN) AS linked_urn,CONVERT(varchar(20),l.type_code) AS link_type,
       CONVERT(date,l.establishedDate) AS link_date,ISNULL(t.archived,0) AS archived,
       CONVERT(nvarchar(255),t.name) AS source_label
FROM dbo.EstablishmentLink l LEFT JOIN dbo.LinkType t ON t.code=l.type_code;
