SELECT CONVERT(integer,URN) AS urn,CONVERT(varchar(20),status_code) AS status_code,
       CONVERT(date,OpenDate) AS open_date,CONVERT(date,CloseDate) AS close_date,
       CONVERT(varchar(20),type_code) AS type_code,
       CONVERT(varchar(20),reasonEstablishmentOpened_code) AS reason_opened_code,
       CONVERT(varchar(20),reasonEstablishmentClosed_code) AS reason_closed_code
FROM dbo.Establishment;
