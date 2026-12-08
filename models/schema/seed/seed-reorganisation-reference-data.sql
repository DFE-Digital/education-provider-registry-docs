-- Target-owned lists; integer IDs are internal and are not BAU LinkType codes.
INSERT INTO education_provider.provider_association_type VALUES
 (1,'Sixth-form partnership'),(2,'Children''s centre association') ON CONFLICT DO NOTHING;
INSERT INTO education_provider.reorganisation_pattern VALUES
 (1,'Succession'),(2,'Merge'),(3,'Amalgamation'),(4,'Split'),
 (5,'Spin-out'),(6,'Transfer between continuing establishments'),
 (7,'Complex reorganisation') ON CONFLICT DO NOTHING;
INSERT INTO education_provider.reorganisation_cause VALUES
 (1,'Academy conversion'),(2,'Fresh start'),(3,'Change of registration regime'),(4,'Change in status') ON CONFLICT DO NOTHING;
INSERT INTO education_provider.reorganisation_outcome VALUES (1,'Closed'),(2,'Opened'),(3,'Continued') ON CONFLICT DO NOTHING;
INSERT INTO education_provider.reorganisation_effect_type VALUES
 (1,'Age range changed'),(2,'Capacity increased'),(3,'Capacity reduced'),
 (4,'Sixth form added'),(5,'Sixth form removed'),(6,'Nursery added'),
 (7,'Nursery removed'),(8,'Religious character changed') ON CONFLICT DO NOTHING;
