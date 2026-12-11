-- Target-owned route identities; source-owned dictionaries are imported from BAU.
INSERT INTO education_provider.academy_route(academy_route_id,name) VALUES
    (1,'Converter'),(2,'Sponsor led')
ON CONFLICT(academy_route_id) DO UPDATE SET name=excluded.name;

-- EPR-owned context codes identify which BAU inspectorate dictionary is used.
INSERT INTO education_provider.inspectorate_category(code,name) VALUES
    ('overseas','Overseas'),('independent','Independent')
ON CONFLICT(code) DO UPDATE SET name=excluded.name;
