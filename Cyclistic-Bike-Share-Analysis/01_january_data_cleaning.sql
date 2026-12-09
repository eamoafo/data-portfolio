-- CYCLISTIC BIKE-SHARE | JANUARY 2025 DATA CLEANING
-- Source: cyclistic_analysis.divvy_trips_202501
-- Destination: cyclistic_analysis.divvy_trips_202501_clean
-- Purpose: preserve original trips, standardize missing station fields,
--          convert timestamp types, and validate the cleaned table.
-- IMPORTANT: This script documents the first-time build. The cleaned table
-- ALREADY exists in our project. DO NOT run the entire script again on the
-- existing database. In particular, never rerun INSERT without rebuilding
-- the destination table deliberately, or you may duplicate records.
-- Run sections separately when recreating in a fresh project environment.

USE cyclistic_analysis;

-- 1. BASELINE: examine the imported dataset (read-only)
SELECT COUNT(*) AS raw_records
FROM divvy_trips_202501;

SELECT ride_id, COUNT(*) AS occurrences
FROM divvy_trips_202501
GROUP BY ride_id
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS raw_records,
    SUM(CASE WHEN start_station_name = '' THEN 1 ELSE 0 END) AS blank_start_names,
    SUM(CASE WHEN start_station_id = '' THEN 1 ELSE 0 END) AS blank_start_ids,
    SUM(CASE WHEN end_station_name = '' THEN 1 ELSE 0 END) AS blank_end_names,
    SUM(CASE WHEN end_station_id = '' THEN 1 ELSE 0 END) AS blank_end_ids
FROM divvy_trips_202501;

-- 2. FIRST-TIME BUILD ONLY: copy the original data, preserving source data.
-- If the clean table already exists, STOP: do not run these statements.
CREATE TABLE divvy_trips_202501_clean LIKE divvy_trips_202501;

INSERT INTO divvy_trips_202501_clean
SELECT * FROM divvy_trips_202501;

-- 3. STANDARDIZE MISSING STATION FIELDS
-- Missing station information is retained as SQL NULL, not deleted.
UPDATE divvy_trips_202501_clean
SET start_station_name = NULL
WHERE start_station_name = '';

UPDATE divvy_trips_202501_clean
SET start_station_id = NULL
WHERE start_station_id = '';

UPDATE divvy_trips_202501_clean
SET end_station_name = NULL
WHERE end_station_name = '';

UPDATE divvy_trips_202501_clean
SET end_station_id = NULL
WHERE end_station_id = '';

-- 4. PRE-CONVERSION CHECKS (read-only)
-- Must inspect and resolve any unexpected results before ALTER TABLE.
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN started_at IS NULL OR started_at = '' THEN 1 ELSE 0 END) AS missing_starts,
    SUM(CASE WHEN ended_at IS NULL OR ended_at = '' THEN 1 ELSE 0 END) AS missing_ends,
    SUM(CASE WHEN NOT REGEXP_LIKE(started_at,
       '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}[.][0-9]{3}$')
       THEN 1 ELSE 0 END) AS bad_start_format,
    SUM(CASE WHEN NOT REGEXP_LIKE(ended_at,
       '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}[.][0-9]{3}$')
       THEN 1 ELSE 0 END) AS bad_end_format
FROM divvy_trips_202501_clean;

-- Original validation showed no missing or malformed timestamp strings.
-- Timestamp parsing and sample CAST checks were also performed manually.
-- 5. FIRST-TIME CONVERSION ONLY: preserve three-digit milliseconds.
ALTER TABLE divvy_trips_202501_clean
MODIFY COLUMN started_at DATETIME(3);

ALTER TABLE divvy_trips_202501_clean
MODIFY COLUMN ended_at DATETIME(3);

-- 6. VERIFY ROWS AND IDENTIFIERS
SELECT
    (SELECT COUNT(*) FROM divvy_trips_202501) AS raw_rows,
    (SELECT COUNT(*) FROM divvy_trips_202501_clean) AS cleaned_rows;

SELECT COUNT(*) AS raw_ids_missing_from_clean
FROM divvy_trips_202501 AS original
LEFT JOIN divvy_trips_202501_clean AS clean
    ON original.ride_id = clean.ride_id
WHERE clean.ride_id IS NULL;

-- 7. VERIFY TIMESTAMP VALUES AGAINST ORIGINAL DATA
SELECT
    COUNT(*) AS joined_trips,
    SUM(CASE WHEN NOT (CAST(original.started_at AS DATETIME(3)) <=> clean.started_at)
        THEN 1 ELSE 0 END) AS changed_starts,
    SUM(CASE WHEN NOT (CAST(original.ended_at AS DATETIME(3)) <=> clean.ended_at)
        THEN 1 ELSE 0 END) AS changed_ends
FROM divvy_trips_202501 AS original
INNER JOIN divvy_trips_202501_clean AS clean
    ON original.ride_id = clean.ride_id;

-- 8. FINAL QUALITY SUMMARY
-- Short and long rides are retained; they are not automatically errors.
SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN ride_id IS NULL OR ride_id = '' THEN 1 ELSE 0 END) AS missing_ride_ids,
    SUM(CASE WHEN started_at IS NULL OR ended_at IS NULL THEN 1 ELSE 0 END) AS missing_timestamps,
    SUM(CASE WHEN started_at >= ended_at THEN 1 ELSE 0 END) AS invalid_trip_durations,
    SUM(CASE WHEN TIMESTAMPDIFF(SECOND, started_at, ended_at) < 60 THEN 1 ELSE 0 END) AS short_trips,
    SUM(CASE WHEN TIMESTAMPDIFF(SECOND, started_at, ended_at) > 86400 THEN 1 ELSE 0 END) AS long_trips,
    SUM(CASE WHEN start_lat IS NULL OR end_lat IS NULL OR start_lng IS NULL OR end_lng IS NULL
              OR start_lat NOT BETWEEN -90 AND 90 OR end_lat NOT BETWEEN -90 AND 90
              OR start_lng NOT BETWEEN -180 AND 180 OR end_lng NOT BETWEEN -180 AND 180
        THEN 1 ELSE 0 END) AS missing_or_out_of_range_coordinates,
    SUM(CASE WHEN start_lat = 0 AND start_lng = 0 THEN 1 ELSE 0 END) AS zero_start_coordinate_pairs,
    SUM(CASE WHEN end_lat = 0 AND end_lng = 0 THEN 1 ELSE 0 END) AS zero_end_coordinate_pairs
FROM divvy_trips_202501_clean;

-- 9. CHECK STANDARDIZED STATION VALUES
SELECT
    SUM(CASE WHEN start_station_name IS NULL THEN 1 ELSE 0 END) AS missing_start_names,
    SUM(CASE WHEN start_station_id IS NULL THEN 1 ELSE 0 END) AS missing_start_ids,
    SUM(CASE WHEN end_station_name IS NULL THEN 1 ELSE 0 END) AS missing_end_names,
    SUM(CASE WHEN end_station_id IS NULL THEN 1 ELSE 0 END) AS missing_end_ids,
    SUM(CASE WHEN start_station_name = '' OR start_station_id = ''
              OR end_station_name = '' OR end_station_id = ''
        THEN 1 ELSE 0 END) AS remaining_blank_station_fields
FROM divvy_trips_202501_clean;

-- Notes: The January session reported 138,628 rows, 2,846 trips under 60
-- seconds, and 8 trips over 86,400 whole seconds. These are observed counts,
-- not instructions to remove rides. TIMESTAMPDIFF(SECOND) truncates fractions.
