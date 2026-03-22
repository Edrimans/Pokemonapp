INSERT INTO locationstbl (location_name)
SELECT 'Default Location'
WHERE NOT EXISTS (
    SELECT 1 FROM locationstbl WHERE location_id = 1
);
