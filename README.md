# FAERS Adverse Drug Reaction Analytics

## Introduction
A data analytics project for the FDA Adverse Event Reporting System (FAERS). The goal of this project is to build a Data Pipeline to clean raw data and extract clinical medical information regarding adverse drug reactions.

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
- Execute analytical queries focused on geriatric risks (patients > 65 years old) to extract actionable pharmacovigilance insights:
  - **Demographics & Polypharmacy:** Group patient records by age buckets using `CASE WHEN` to evaluate population distribution and data completeness.
  - **Severity vs. Frequency:** Utilize the `serious_death = 1` flag to filter fatal outcomes, revealing that highly reported lifestyle drugs (e.g., Mounjaro) differ significantly from drugs with the highest mortality rates (e.g., Ondansetron, Carbidopa/Levodopa).
  - **Safety Signal Deep-Dive:** Perform complex 3-table `JOIN`s to isolate specific adverse reactions (`reaction_term`) associated with fatal outcomes for targeted drugs. This successfully segregates actual drug toxicity (e.g., Ventricular fibrillation) from confounding factors like medical errors (Off-label use) or underlying disease progression.