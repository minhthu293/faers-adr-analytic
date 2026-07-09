-- 1. Demographic Distribution: Patient grouping by standardized age
-- Insight: Identifies the proportion of elderly patients and quantifies missing data (Unknown).
SELECT 
    CASE 
        WHEN standardized_age < 18 THEN 'Child'
        WHEN standardized_age >= 18 AND standardized_age <= 65 THEN 'Adult'
        WHEN standardized_age > 65 THEN 'Elderly'
        ELSE 'Unknown' 
    END AS age_group,
    COUNT(*) AS total_reports
FROM reports_clean
GROUP BY 1
ORDER BY total_reports DESC;


-- 2. Polypharmacy in Geriatrics: Top 10 most frequently reported drugs
-- Insight: Highlights heavily prescribed drugs (e.g., Mounjaro) driven by market trends.
SELECT d.drug_name, COUNT(*) AS report_count
FROM reports_clean r
JOIN drugs_clean d ON r.report_id = d.report_id
WHERE r.standardized_age > 65
GROUP BY d.drug_name
ORDER BY report_count DESC
LIMIT 10;


-- 3. Severity Outcome: Top 10 drugs associated with fatal outcomes (Death)
-- Insight: Contrasts with general frequency. Reveals high-risk clinical profiles 
-- (e.g., Ondansetron, Carbidopa/Levodopa) using the serious_death flag.
SELECT d.drug_name, COUNT(*) AS fatal_reports
FROM reports_clean r
JOIN drugs_clean d ON r.report_id = d.report_id
WHERE r.standardized_age > 65 AND r.serious_death = '1'
GROUP BY d.drug_name
ORDER BY fatal_reports DESC
LIMIT 10;


-- 4. Safety Signal Deep-Dive: Specific clinical reactions causing death (Ondansetron focus)
-- Insight: Uses a 3-table JOIN to separate actual drug toxicity (e.g., Ventricular fibrillation) 
-- from confounding factors like medication errors (Off-label use) or disease progression (COPD).
SELECT rx.reaction_term, COUNT(*) AS reaction_count
FROM reports_clean r
JOIN drugs_clean d ON r.report_id = d.report_id
JOIN reactions_clean rx ON r.report_id = rx.report_id
WHERE r.standardized_age > 65 
  AND r.serious_death = '1' 
  AND d.drug_name = 'ONDANSETRON'
GROUP BY rx.reaction_term
ORDER BY reaction_count DESC
LIMIT 10;