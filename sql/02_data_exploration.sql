-- 1. Check for duplicate reports in the reports table
SELECT report_id, COUNT(*) AS appearance_count
FROM reports
GROUP BY report_id
HAVING COUNT(*) > 1;

-- 2. Check for cases with abnormal ages (outliers)
SELECT report_id, age
FROM reports
WHERE age < 0 OR age > 120;

-- 3. Check the number of rows with missing drug names in the drugs table
SELECT COUNT(*) AS missing_drug_name
FROM drugs
WHERE drug_name IS NULL OR drug_name = '';

-- 4. Check the number of rows with missing reaction outcomes in the reactions table
SELECT COUNT(*) AS missing_reaction_outcome
FROM reactions
WHERE reaction_outcome IS NULL;

-- 5. Calculate the frequency of age unit codes
SELECT age_unit, count(*)
FROM reports
GROUP BY age_unit;
