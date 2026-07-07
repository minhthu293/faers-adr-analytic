CREATE TABLE reports (
report_id VARCHAR(50) PRIMARY KEY,
receipt_date TEXT,
age INTEGER,
age_unit INTEGER,
sex INTEGER,
serious INTEGER,
serious_death INTEGER,
serious_hospitalization INTEGER
);

CREATE TABLE drugs (
drug_id SERIAL PRIMARY KEY,
report_id VARCHAR(50),
drug_name TEXT,
drug_characterization INTEGER,
route TEXT,
CONSTRAINT fk_drugs_reports FOREIGN KEY (report_id) REFERENCES reports(report_id));
CREATE INDEX idx_drugs ON drugs(report_id);

CREATE TABLE reactions (
reaction_id SERIAL PRIMARY KEY,
report_id VARCHAR(50),
reaction_term TEXT,
reaction_outcome INTEGER,
CONSTRAINT fk_reactions_reports FOREIGN KEY (report_id) REFERENCES reports(report_id));
CREATE INDEX idx_reactions ON reactions(report_id);

