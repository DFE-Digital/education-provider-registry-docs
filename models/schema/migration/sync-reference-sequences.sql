DO $$ DECLARE r record; last_id bigint; BEGIN
FOR r IN SELECT table_name,column_name FROM information_schema.columns
    WHERE table_schema='education_provider' AND is_identity='YES' LOOP
    EXECUTE format('SELECT max(%I) FROM education_provider.%I',r.column_name,r.table_name) INTO last_id;
    PERFORM setval(pg_get_serial_sequence('education_provider.'||r.table_name,r.column_name),coalesce(last_id,1),last_id IS NOT NULL);
END LOOP; END $$;