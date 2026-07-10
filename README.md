# FAERS Adverse Drug Reaction Analytics

## Business Problem
Pharmacovigilance teams receive millions of spontaneous adverse event reports every year. However, extracting clinically meaningful safety signals from raw FAERS data remains challenging because of semi-structured JSON files, missing demographic information, and duplicated reports. 

This project builds an end-to-end data pipeline to clean, structure, and analyze this data to extract actionable pharmacovigilance insights from adverse drug reaction reports, specifically focusing on geriatric risks.

## Project Highlights
- **Built ETL pipeline** using Python to process complex JSON files across 4 quarters.
- **Processed over 1.4 million** spontaneous adverse event reports.
- **Designed relational database (3NF)** to normalize clinical data.
- **Optimized PostgreSQL storage** by 37% through targeted table rewriting.
- **Developed an interactive Power BI dashboard** for visual risk assessment.
- **Generated clinical safety insights** uncovering severe medication errors and direct toxicities.

## Dataset Overview
- **Source:** openFDA Drug Event API (FAERS)
- **Coverage:** 2025 Q1–Q4
- **Format:** Semi-structured JSON
- **Volume:** ~1.4M+ reports
- **Entities:**
  - Reports
  - Drugs
  - Reactions

## Data Model (ERD)
```mermaid
erDiagram
    REPORTS ||--|{ DRUGS : "contains"
    REPORTS ||--|{ REACTIONS : "manifests"

    REPORTS {
        string report_id PK
        date receipt_date
        int age
        string age_unit
        string sex
        boolean serious
        boolean serious_death
    }
    DRUGS {
        string report_id FK
        string drug_name
        string route
    }
    REACTIONS {
        string report_id FK
        string reaction_term
        string reaction_outcome
    }
```

## Tech Stack
* **Data Extraction & Transformation:** Python
* **Database & Data Warehousing:** PostgreSQL (DBeaver)
* **Data Visualization & BI:** Power BI

## Skills Demonstrated
- Python ETL
- JSON Processing
- Data Modeling
- PostgreSQL
- SQL
- Data Cleaning
- Exploratory Data Analysis
- Business Analysis
- Power BI
- Healthcare Analytics

## Project Structure
```text
faers-adr-analytics/
├── data/           # Raw JSONs and transformed CSVs
├── scripts/        # Python ETL scripts (e.g., extract_faers.py)
├── sql/            # SQL scripts (01 to 04) for schema, cleaning, and analysis
├── dashboards/     # Power BI files (.pbix)
├── images/         # Dashboard screenshots
└── README.md
```

## Data Pipeline Architecture

### 1. Database Initialization (`sql/01_init_schema.sql`)
- Build the core 3-table architecture: `reports`, `drugs`, `reactions`.
- Establish Primary Keys, Foreign Keys, and Indexes to optimize query performance.

### 2. Data Exploration & Diagnostics (`sql/02_data_exploration.sql`)
- A set of Test Cases used to review the Raw Data.
- Detect outliers (e.g., age > 120) and calculate the amount of Missing Values in critical columns.

### 3. Data Cleaning & Standardization (`sql/03_data_cleaning.sql`)
- Automate the creation of the Clean Data Layer:
  - **reports_clean:** Use `CASE WHEN` to standardize all age unit codes (Years, Months, Weeks, Days, Hours) into a single standard metric: Years.
  - **reactions_clean:** Filter out over 160,000 records without clinical value (missing `reaction_outcome`).
  - **drugs_clean:** Rebuild the physical table to remove PostgreSQL Storage Bloat, reducing storage size by 37% (from 657MB to 412MB).

### 4. Data Analysis & Clinical Insights (`sql/04_data_analysis.sql`)
Execute analytical queries and visualize the aggregated datasets in Power BI to evaluate geriatric risks (patients > 65 years old). 

**Key Clinical Insights Extracted:**
* **The Data Quality Gap (Demographics):** The elderly group constitutes a significant portion of reports (22.01% with 312K cases). However, nearly 40% of the entire FAERS dataset lacks age data (Unknown), highlighting a critical data completeness challenge in real-world voluntary reporting systems.
* **The Frequency vs. Severity Paradox:** The most frequently reported drugs are driven by market trends and chronic treatments (e.g., Mounjaro at 32K reports). Conversely, filtering by fatal outcomes (`serious_death = 1`) completely shifts the risk profile to narrow-therapeutic and specialty drugs like Ondansetron (2.9K deaths), Acetaminophen, and Carbidopa/Levodopa.
* **Root Cause Analysis (Ondansetron Case Study):** A deep-dive 3-table `JOIN` isolating Ondansetron fatalities revealed two distinct risk categories:
    * **Direct Toxicity:** 1,180 fatal cases were linked to Ventricular Fibrillation, validating the black-box warning for QT prolongation in elderly patients.
    * **Medication Errors & Confounders:** A high mortality rate was also associated with "Off-label use" (1,373 cases) and underlying disease progression (COPD, Pleural effusion), indicating severe adherence and polypharmacy issues in geriatric care.

## Business Recommendations
Based on the data, the following strategic actions are recommended:
* **Strengthen Pharmacovigilance:** Increase monitoring and enforce ECG checks for elderly patients prescribed QT-prolonging medications like Ondansetron.
* **Investigate Prescribing Habits:** Investigate the frequent off-label use associated with fatal outcomes to enforce stricter clinical adherence.
* **Improve Reporting Systems:** Encourage improvements in demographic data completeness to enhance future pharmacovigilance analyses.

## Final Dashboard
![FAERS Pharmacovigilance Dashboard](images/dashboard_final.png)

## How to Reproduce

**Prerequisites**
- Python 3.x
- PostgreSQL
- DBeaver (or any SQL client)
- Power BI Desktop

**Steps**
1. Execute `scripts/extract_faers.py` to parse raw JSON datasets into structured CSV files.
2. Run the SQL scripts in the `sql/` directory sequentially (01 to 04) via DBeaver to initialize schemas, clean anomalies, and generate aggregated datasets.
3. Open `dashboards/faers_geriatric_risk_dashboard.pbix` with Power BI Desktop to interact with the visual insights.