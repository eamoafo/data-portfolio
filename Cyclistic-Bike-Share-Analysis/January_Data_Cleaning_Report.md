# Cyclistic Bike-Share Analysis
## January 2025 Data Cleaning Report

### 1. Dataset Overview

The January 2025 Divvy bike-share dataset contained **138,628 trip records**. MySQL Workbench was used to assess data quality, standardize missing values, convert data types, and validate the cleaned dataset.

The original dataset was preserved, while a separate working table named `divvy_trips_202501_clean` was created for cleaning operations.

### 2. Data Cleaning Procedures

#### Duplicate Records
Checked for duplicate ride identifiers using SQL `GROUP BY` and `HAVING` statements. No duplicate ride IDs were identified.

#### Missing Values
Identified missing starting- and ending-station information represented by empty strings.

- Starting station names and IDs: **22,852** records each.
- Ending station names and IDs: **24,012** records each.

Converted these empty strings to SQL `NULL` in the working table. Records were retained to avoid unnecessary data loss.

#### Timestamp Standardization
Converted `started_at` and `ended_at` from `TEXT` to `DATETIME(3)` to support date calculations while preserving millisecond precision.

Validated the converted timestamps against the original dataset. No differences were detected among matched records.

#### Trip Duration Validation
Checked for missing timestamps, invalid chronological ordering, and unusual trip durations.

| Validation Check | Result |
|---|---:|
| Missing timestamps | 0 |
| Nonpositive trip durations | 0 |
| Trips shorter than 60 seconds | 2,846 |
| Trips exceeding 24 complete hours | 8 |

Unusually short and long trips were retained because there was insufficient evidence to classify them as erroneous.

#### Categorical Data Validation
Confirmed the expected membership categories (`member`, `casual`) and bicycle types (`classic_bike`, `electric_bike`).

#### Geographical Coordinate Validation
Checked for missing coordinates, values outside valid latitude and longitude ranges, and `(0, 0)` coordinate pairs.

No issues were identified by these checks.

### 3. Final Validation

All **138,628 trip records** were retained in the cleaned dataset.

Checks confirmed that the original ride IDs were preserved and no starting or ending timestamp differences were detected.

### 4. Cleaning Decisions and Limitations

- Standardized missing station information to SQL `NULL` without deleting trips.
- Retained unusually short and long trips for consideration during analysis.
- Preserved the original dataset separately from the cleaned working table.
- Limited the project to January 2025; findings may not represent seasonal riding patterns throughout the year.

### 5. Next Steps

Conduct exploratory data analysis using the cleaned January dataset to compare the riding behavior of casual riders and annual members.
