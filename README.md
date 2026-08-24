# Horizon Financial Group — Loan Default Risk Analysis

## Project Overview

This project analyzes 601 personal loans issued during 2024 and 2025 to identify the borrower and loan characteristics most associated with default. The analysis was completed using Excel and SQL Server, with the goal of recommending data-driven underwriting thresholds that reduce the portfolio default rate toward the company’s 12% target.

## Business Problem

Horizon Financial Group recorded 146 defaults across 601 loans, producing an overall default rate of 24.3%. This is 12.3 percentage points above the company’s target.

The analysis focuses on:

* Default rates across credit-score ranges
* The relationship between debt-to-income ratio and default
* Employment stability and borrower characteristics
* Risk differences across loan purposes and terms
* Combined credit-score and DTI risk
* The potential impact of revised underwriting rules

## Tools Used

* Microsoft Excel
* PivotTables and PivotCharts
* Excel formulas and statistical testing
* SQL Server
* SQL Server Management Studio
* GitHub

## Dataset

The analysis uses two related datasets:

* `borrower_profiles.csv`: 500 borrower profiles containing demographics, income, credit score, employment, home ownership, and existing debt
* `loan_applications.csv`: 601 loan records containing loan amount, term, interest rate, DTI, repayment status, delinquency, and default outcome

The datasets were joined using `borrower_id`.

## Data Preparation

The preparation process included:

* Validating row counts and table relationships
* Checking for duplicate loan IDs
* Confirming that all applications matched a borrower profile
* Creating credit-score, DTI, and employment-tenure groups
* Building a combined SQL analysis view
* Creating reusable risk flags and proposed underwriting decisions

## Key Findings

### Portfolio Performance

* Total loans: 601
* Total defaults: 146
* Overall default rate: 24.3%
* Target default rate: 12.0%
* Gap above target: 12.3 percentage points

### Credit Score

Credit score was the strongest numeric predictor of default, with a correlation of `-0.286`.

| Credit-score range | Default rate |
| ------------------ | -----------: |
| 520–599            |        49.1% |
| 600–649            |        29.0% |
| 650–699            |        28.0% |
| 700–749            |        16.3% |
| 750+               |        11.7% |

Borrowers with scores below 600 defaulted at more than four times the company’s target rate.

### Debt-to-Income Ratio

Default risk increased sharply once DTI reached 40%.

| DTI range | Default rate |
| --------- | -----------: |
| Below 30  |        14.3% |
| 30–39.9   |        11.2% |
| 40–49.9   |        23.7% |
| 50–59.9   |        31.3% |
| 60+       |        36.0% |

### Employment Tenure

Borrowers with less than two years of employment had a 34.5% default rate, compared with 22.6% for borrowers with at least two years of employment. The difference was statistically significant with `p = 0.034`.

### Loan Purpose

Wedding loans had the highest default rate at 32.1%, followed by home-improvement loans at 28.6% and auto loans at 27.1%. Medical-expense loans had the lowest observed rate at 20.6%.

### Combined Risk

The highest-risk segment consisted of borrowers with both weak credit and high DTI:

* Score 520–599 and DTI 60+: 62.5% default rate
* Score 520–599 and DTI 50–59.9: 53.9%
* Score 600–649 and DTI 50–59.9: 50.0%

## Recommended Underwriting Policy

The proposed underwriting rules are:

* Decline applications with a credit score below 600 or DTI of 60% or higher
* Manually review applicants with a credit score of 600–649
* Manually review applicants with DTI above 45%
* Manually review applicants with less than two years of employment
* Automatically approve applicants who meet all primary credit, DTI, and employment requirements

## Estimated Policy Impact

| Metric                               |                 Result |
| ------------------------------------ | ---------------------: |
| Automatically approved loans         |                    169 |
| Approval share                       |                  28.1% |
| Defaults within approved group       |                     17 |
| Expected approved-group default rate |                  10.1% |
| Default-rate reduction               | 14.2 percentage points |

The approved group’s estimated default rate falls below the company’s 12% target. Because the proposed policy automatically approves only 28.1% of applications, it should be piloted and monitored before full implementation.

## Dashboard

![Loan Default Risk Dashboard](images/loan_default_risk_dashboard.png)

## SQL Analysis

The SQL script includes:

* Data validation
* Borrower and loan joins
* Risk-bucket creation
* Default-rate segmentation
* Correlation calculations
* Combined credit-score and DTI analysis
* Underwriting-policy simulation
* Reusable analysis and decision views

## Project Structure

```text
horizon-financial-risk-analysis/
├── dashboard/
│   └── Horizon_Financial_Risk_Dashboard.xlsx
├── data/
│   ├── borrower_profiles.csv
│   └── loan_applications.csv
├── images/
│   └── loan_default_risk_dashboard.png
├── sql/
│   └── Horizon_Financial_Risk_Analysis.sql
└── README.md
```

## Limitations

* The dataset is relatively small and should be validated with a larger loan portfolio.
* The analysis identifies associations rather than proving causation.
* Newer loans may not have had enough time to reach their final repayment outcome.
* The proposed underwriting policy should be back-tested and monitored for approval volume, profitability, and fairness before production use.

## Conclusion

Credit score and DTI are the strongest practical indicators of default risk in this portfolio. Employment tenure provides an additional review signal, while loan purpose, term, income, and other borrower characteristics have weaker relationships. Applying the proposed underwriting rules reduces the observed default rate of the automatically approved group from 24.3% to approximately 10.1%.
