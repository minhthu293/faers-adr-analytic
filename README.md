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