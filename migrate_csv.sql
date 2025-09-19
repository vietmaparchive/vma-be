-- Write this SQL code into Neon query editor and run.
-- 1. Create enums
CREATE TYPE ext_source_enum AS ENUM ('internet_archive');

CREATE TYPE georef_status_enum AS ENUM ('pending', 'success', 'failed');

CREATE TYPE entity_type_enum AS ENUM ('map', 'photography', 'portrait');

-- 2. Create final artifact table
CREATE TABLE artifact (
    uuid UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- From CSV
    ext_id VARCHAR,  -- CSV "id"
    display_name VARCHAR NOT NULL,  -- CSV "name"
    year INT,  -- CSV "year"
    category VARCHAR,  -- CSV "type"
    sub_category VARCHAR,  -- CSV "type_detail"
    georef_status georef_status_enum,  -- derived from CSV "georef"
    remarks TEXT,  -- CSV "check"
    manifest_url VARCHAR,  -- CSV "manifest_url"
    handle VARCHAR UNIQUE,  -- CSV "Internet Archive ID"
    description TEXT,  -- CSV "Note"

    -- From schema but not in CSV
    ext_source ext_source_enum NOT NULL DEFAULT 'internet_archive',
    entity_type entity_type_enum DEFAULT 'map',
    image_service_id VARCHAR,
    tile_url_template VARCHAR,

    -- Audit fields
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- 3. Create a staging table that matches the CSV header exactly
CREATE TABLE artifact_staging (
    name VARCHAR,
    id VARCHAR,
    year VARCHAR,
    type VARCHAR,
    georef VARCHAR,
    check_field VARCHAR,
    manifest_url VARCHAR,
    type_detail VARCHAR,
    internet_archive_id VARCHAR,
    note TEXT,
    extra_field TEXT  -- "For Internet Archive..." column, ignored later
);

-- 4. Import CSV into artifact_staging
-- In Neon, do (replace FILEPATH with your local path):
-- \copy artifact_staging FROM 'FILEPATH.csv' WITH CSV HEADER;

-- 5. Transform + insert into final table
INSERT INTO artifact (
    ext_id,
    display_name,
    year,
    category,
    sub_category,
    georef_status,
    remarks,
    manifest_url,
    handle,
    description
)
SELECT
    id AS ext_id,
    name AS display_name,
    NULLIF(year, '')::INT,
    type AS category,
    type_detail AS sub_category,
    CASE
        WHEN georef ILIKE 'TRUE' THEN 'success'
        WHEN georef ILIKE 'FALSE' THEN 'failed'
        ELSE 'pending'
    END::georef_status_enum,
    check_field AS remarks,
    manifest_url,
    internet_archive_id AS handle,
    note AS description
FROM artifact_staging;
