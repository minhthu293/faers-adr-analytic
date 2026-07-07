-- 1. Process Reports table: Standardize age_unit codes (800-805) to a single unit (Years)
DROP TABLE IF EXISTS reports_clean;
CREATE TABLE reports_clean AS 
SELECT *,
    CASE
        WHEN age_unit = 800 THEN age * 10.0
        WHEN age_unit = 801 THEN age
        WHEN age_unit = 802 THEN age / 12.0
        WHEN age_unit = 803 THEN age / 52.0
        WHEN age_unit = 804 THEN age / 365.0
        WHEN age_unit = 805 THEN age / (365.0 * 24)
        ELSE NULL
    END AS standardized_age,
    CASE
        WHEN sex = 1 THEN 'Male'
        WHEN sex = 2 THEN 'Female'
        ELSE 'Unknown'
    END AS standardized_sex
FROM reports;

-- 2. Process Reactions table: Filter out reports with missing outcomes
DROP TABLE IF EXISTS reactions_clean;
CREATE TABLE reactions_clean AS 
SELECT * FROM reactions
WHERE reaction_outcome IS NOT NULL;

-- 3. Process Drugs table: Clone clean data and remove storage bloat
DROP TABLE IF EXISTS drugs_clean;
CREATE TABLE drugs_clean AS 
SELECT * FROM drugs;
