# Loan Default Risk Dashboard

An end-to-end credit risk analytics project using MySQL and Power BI
to investigate loan defaults, identify risk concentrations and
evaluate a rule-based manual review simulation.

**Domain:** Banking, Financial Services and Insurance (BFSI)  
**Tools:** MySQL 8.0, Power BI, Power Query, DAX  
**Dataset:** Credit Risk Dataset (https://www.kaggle.com/datasets/laotse/credit-risk-dataset)

## Business Problem

Credit teams need to understand where loan defaults are concentrated
and how limited manual review capacity could be allocated.

This project investigates three business questions:

- Which customer segments experience the highest historical default rates?
- Which loan and borrower characteristics are associated with default?
- How effectively can an explainable scoring framework concentrate
  historical defaults within a smaller review population?

## Dashboard Preview

### 1. Portfolio Overview

![Portfolio Overview](screenshots/01_portfolio_overview.png)

Provides an executive summary of loan volume, default frequency,
defaulted principal and portfolio risk distribution.

### 2. Risk Drivers

![Risk Drivers](screenshots/02_risk_drivers.png)

Explores default patterns across income, loan-to-income ratio,
employment length and previous default history.

An interactive heatmap examines the relationship between income
and relative loan burden.

### 3. Review Simulation

![Review Simulation](screenshots/03_review_simulation.png)

Compares review scenarios using workload, precision and default
capture rate, with a record-level historical review queue.

## Portfolio Summary

| KPI | Value |
|---|---:|
| Total Loans | 32,581 |
| Total Loan Amount | 312.43M |
| Defaulted Loans | 7,108 |
| Default Rate | 21.82% |
| Defaulted Principal | 77.13M |
| Average Loan Amount | 9,589.37 |
| Average Interest Rate | 11.01% |
| Average Loan-to-Income Ratio | 17.06% |

The source dataset does not specify a currency.

## Project Architecture

```text
Raw CSV Dataset
       |
       v
MySQL Staging Table
       |
       v
Data Quality Assessment
       |
       v
Cleaned Analytical Table
       |
       v
SQL Segmentation and Risk Scoring Views
       |
       v
Analytical CSV Export
       |
       v
Power Query and DAX
       |
       v
Interactive Power BI Dashboard
```

## Data Cleaning and Validation

A staging table was created to preserve the original dataset
before applying transformations.

| Data Quality Issue | Records | Treatment |
|---|---:|---|
| Missing employment length | 895 | Preserved as NULL |
| Missing interest rate | 3,116 | Preserved as NULL |
| Implausible ages | 5 | Flagged and set to NULL |
| Impossible employment durations | 2 | Flagged and set to NULL |
| LTI discrepancies | 429 | Recalculated and flagged |
| Records in matching groups | 330 | Retained and flagged |

All 32,581 records were preserved during cleaning.

Matching records were retained because the source dataset lacks
an original unique loan identifier.

An additional data quality investigation revealed that all 429
LTI discrepancies had reported ratios below the independently
calculated values, with an average difference of 3.06 percentage
points.

## Key Business Insights

### Loan burden

Only 12.76% of borrowers took loans worth 30% or more of their 
annual income, yet they contributed to 39.36% of all defaults.

Within this group, 67.31% of loans defaulted, approximately 
3.09 times the overall default rate of 21.82%.

### Income

The lowest income bracket recorded a 54.44% default rate,
compared with 8.71% for the highest income bracket.

### Loan purpose

Debt consolidation recorded the highest default rate at 28.59%.

Medical loans accounted for the largest defaulted principal,
approximately 18.15M.

### Previous default history

Borrowers with a recorded previous default experienced a 37.81%
default rate, compared with 18.39% among those without one.

### Employment history

Records with unavailable employment information experienced a
31.55% default rate, highlighting the analytical importance of
preserving missing values.

## Risk Scoring Methodology

An explainable indicator-count framework was developed for
retrospective analysis.

| Indicator | Points |
|---|---:|
| Calculated LTI >= 30% | 1 |
| Previous default recorded | 1 |

The loan outcome was excluded from score calculation to avoid
direct target leakage.

### Historical Performance

| Score | Category | Loans | Defaults | Default Rate |
|---:|---|---:|---:|---:|
| 0 | Low | 23,498 | 2,751 | 11.71% |
| 1 | Medium | 8,264 | 3,744 | 45.30% |
| 2 | High | 819 | 613 | 74.85% |

The highest scoring category experienced approximately 6.39 times
the default rate of the lowest scoring category.

## Review Scenario Evaluation

Two hypothetical review scenarios were compared.

| Metric | Focused Review | Expanded Review |
|---|---:|---:|
| Records Flagged | 819 | 9,083 |
| Review Workload | 2.51% | 27.88% |
| Defaults Captured | 613 | 4,357 |
| Default Capture Rate | 8.62% | 61.30% |
| Precision | 74.85% | 47.97% |

The expanded scenario included 27.88% of historical records and
captured 61.30% of observed defaults.

This illustrates the trade-off between review workload and
historical default capture.

## Technical Skills Demonstrated

### SQL

- Data profiling and validation
- Missing-value handling
- Duplicate identification
- Common Table Expressions
- Window functions
- Conditional aggregation
- CASE expressions
- Data type conversion
- Reusable analytical views
- Data reconciliation

### Power BI

- Power Query
- DAX measures and calculated columns
- Filter context and CALCULATE
- Dynamic conditional formatting
- Disconnected tables
- Interactive slicers
- Matrix heatmaps
- Page navigation
- Visual interactions
- KPI development

## Repository Structure

```text
Loan-Default-Risk-Dashboard/
├── data/
├── sql/
├── powerbi/
├── screenshots/
└── README.md
```

## How to Reproduce

1. Download or clone this repository.
2. Install MySQL 8.0+ and Power BI Desktop.
3. Execute the SQL scripts in order against a fresh database.
4. Export all records from vw_loan_dashboard as loan_dashboard.csv.
5. Open the Power BI file.
6. Update the CSV source path in Power Query if required.
7. Refresh the report.

## Limitations

- No geographical or date fields are available.
- Original borrower and application identifiers are unavailable.
- Defaulted principal cannot establish realized financial losses.
- Observed associations do not establish causation.
- Scoring thresholds were informed by exploratory analysis of
  the same dataset used for evaluation.
- Results represent in-sample historical performance.
- The score is not a calibrated probability of default.
- The framework is an educational prototype and has not been
  validated for operational lending decisions.

## Future Improvements

- Independent out-of-sample validation.
- Sensitivity analysis of scoring thresholds.
- Comparison against existing loan grades.
- Time-based portfolio monitoring using dated loan records.
- Fairness and stability assessment before operational use.

## Dataset

[Credit Risk Dataset — Kaggle](https://www.kaggle.com/datasets/laotse/credit-risk-dataset)

Source: Lao Tse

Dataset license: CC0 Public Domain
