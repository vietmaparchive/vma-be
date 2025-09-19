# Map Artifact Data Pipeline

A PostgreSQL data pipeline for importing historical map metadata into a Neon database.

## Overview

This pipeline processes historical map artifact data from CSV format and imports it into a structured PostgreSQL database with proper data types, enums, and conflict handling.

## Files

- **`migrate_csv.sql`** - Database schema definitions including enums and table structures
- **`migrate_csv.psql`** - Data import commands for staging and final table operations
- **`Map-List.csv`** - Source CSV file containing historical map metadata

## Prerequisites

- Neon PostgreSQL database
- `psql` command-line tool
- Access to the CSV file on your local system

## Quick Start

### 1. Create Database Schema

1. Open the **Neon SQL Editor**
2. Copy and paste the entire contents of `migrate_csv.sql`
3. Execute the script

This creates:

- Enum types: `ext_source_enum`, `georef_status_enum`, `entity_type_enum`
- Main `artifact` table for final data storage
- Temporary `artifact_staging` table for data processing

### 2. Connect to Database

Open your terminal and connect to your Neon database:

```bash
psql "postgresql://<user>:<password>@<neon-host>/<dbname>?sslmode=require&channel_binding=require"
```

Replace the placeholders with your actual Neon connection details.

### 3. Load Data into Staging

In the `psql` terminal, copy and paste the contents of `migrate_csv.psql`.

This process:

- Truncates the staging table (removes any existing data)
- Copies CSV data into `artifact_staging`
- Displays the number of imported rows

### 4. Transform and Insert Final Data

Continue in the same `psql` session or use the Neon SQL Editor to run the transformation queries from `migrate_csv.psql`.

The transformation process:

- **Data Cleaning**: Handles null values and data type conversions
- **Enum Mapping**: Maps georeferencing status to proper enum values (`success`, `failed`, `pending`)
- **Type Casting**: Converts year strings to integers
- **Conflict Resolution**: Uses `handle` (Internet Archive ID) as unique key with upsert logic
- **Data Integrity**: Maintains referential integrity and handles duplicates

### 5. Verify Import Success

Run these verification queries:

```sql
-- Check total record count
SELECT COUNT(*) FROM artifact;

-- Review georeferencing status distribution
SELECT georef_status, COUNT(*)
FROM artifact
GROUP BY georef_status;

-- Sample data inspection
SELECT handle, title, year, georef_status
FROM artifact
LIMIT 10;
```

### 6. Cleanup (Optional)

Once you've verified the import, you can remove the staging table:

```sql
DROP TABLE artifact_staging;
```

## Data Pipeline Features

### Staging Strategy

- Uses a temporary staging table for safe data processing
- Allows for data validation before final insertion
- Enables rollback if issues are discovered

### Data Transformations

- **Georeferencing Status**: Maps text values to standardized enums
- **Year Handling**: Converts string years to proper integer types
- **Handle Standardization**: Uses Internet Archive IDs as unique identifiers

## Troubleshooting

### Common Issues

**CSV Import Errors**

- Check that `Map-List.csv` is accessible from your current directory
- Verify CSV format and headers match expected schema
- Ensure proper encoding (UTF-8 recommended)

**Data Type Errors**

- Review year values for non-numeric entries
- Check enum mappings for unexpected status values

## Database Schema

### Main Tables

- **`artifact`**: Primary table for storing map metadata
- **`artifact_staging`**: Temporary table for data processing

### Enum Types

- **`ext_source_enum`**: External source identifiers
- **`georef_status_enum`**: Georeferencing completion status
- **`entity_type_enum`**: Artifact entity classification
