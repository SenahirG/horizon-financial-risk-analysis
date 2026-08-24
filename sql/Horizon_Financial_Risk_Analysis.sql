USE HorizonFinancialRisk;
GO

SELECT COUNT(*) AS borrower_count
FROM dbo.borrower_profiles;

SELECT TOP 5 *
FROM dbo.borrower_profiles;


USE HorizonFinancialRisk;
GO

SELECT COUNT(*) AS loan_application_count
FROM dbo.loan_applications;

SELECT TOP 5 *
FROM dbo.loan_applications;



USE HorizonFinancialRisk;
GO

-- Number of unique borrowers in loan applications
SELECT COUNT(DISTINCT borrower_id) AS unique_borrowers
FROM dbo.loan_applications;

-- Check for applications without a matching borrower
SELECT COUNT(*) AS unmatched_applications
FROM dbo.loan_applications AS l
LEFT JOIN dbo.borrower_profiles AS b
    ON l.borrower_id = b.borrower_id
WHERE b.borrower_id IS NULL;

-- Check for duplicate loan IDs
SELECT loan_id, COUNT(*) AS duplicate_count
FROM dbo.loan_applications
GROUP BY loan_id
HAVING COUNT(*) > 1;



USE HorizonFinancialRisk;
GO

CREATE OR ALTER VIEW dbo.vw_loan_risk_analysis AS
SELECT
    l.loan_id,
    l.borrower_id,
    l.application_date,
    l.loan_purpose,
    l.loan_amount,
    l.term_months,
    l.interest_rate,
    l.monthly_payment,
    l.dti_ratio,
    l.loan_status,
    l.days_delinquent,
    l.defaulted,

    b.age,
    b.state,
    b.education_level,
    b.employment_status,
    b.years_employed,
    b.annual_income,
    b.credit_score,
    b.home_ownership,
    b.dependents,
    b.existing_monthly_debt,

    CASE
        WHEN b.credit_score < 600 THEN '520-599'
        WHEN b.credit_score < 650 THEN '600-649'
        WHEN b.credit_score < 700 THEN '650-699'
        WHEN b.credit_score < 750 THEN '700-749'
        ELSE '750+'
    END AS credit_score_range,

    CASE
        WHEN l.dti_ratio < 30 THEN 'Below 30'
        WHEN l.dti_ratio < 40 THEN '30-39.9'
        WHEN l.dti_ratio < 50 THEN '40-49.9'
        WHEN l.dti_ratio < 60 THEN '50-59.9'
        ELSE '60+'
    END AS dti_bucket,

    CASE
        WHEN b.years_employed < 2 THEN 'Under 2 years'
        WHEN b.years_employed <= 5 THEN '2-5 years'
        WHEN b.years_employed <= 10 THEN '6-10 years'
        ELSE '11+ years'
    END AS employment_tenure

FROM dbo.loan_applications AS l
INNER JOIN dbo.borrower_profiles AS b
    ON l.borrower_id = b.borrower_id;
GO

SELECT TOP 10 *
FROM dbo.vw_loan_risk_analysis;




USE HorizonFinancialRisk;
GO

-- 1. Overall default rate
SELECT
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct
FROM dbo.vw_loan_risk_analysis;


-- 2. Default rate by credit-score range
SELECT
    credit_score_range,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct
FROM dbo.vw_loan_risk_analysis
GROUP BY credit_score_range
ORDER BY
    CASE credit_score_range
        WHEN '520-599' THEN 1
        WHEN '600-649' THEN 2
        WHEN '650-699' THEN 3
        WHEN '700-749' THEN 4
        WHEN '750+' THEN 5
    END;





USE HorizonFinancialRisk;
GO

SELECT
    dti_bucket,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct,
    ROUND(AVG(dti_ratio), 2) AS average_dti
FROM dbo.vw_loan_risk_analysis
GROUP BY dti_bucket
ORDER BY
    CASE dti_bucket
        WHEN 'Below 30' THEN 1
        WHEN '30-39.9' THEN 2
        WHEN '40-49.9' THEN 3
        WHEN '50-59.9' THEN 4
        WHEN '60+' THEN 5
    END;




USE HorizonFinancialRisk;
GO

SELECT
    employment_tenure,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct,
    ROUND(AVG(CAST(years_employed AS DECIMAL(10,2))), 2)
        AS average_years_employed
FROM dbo.vw_loan_risk_analysis
GROUP BY employment_tenure
ORDER BY
    CASE employment_tenure
        WHEN 'Under 2 years' THEN 1
        WHEN '2-5 years' THEN 2
        WHEN '6-10 years' THEN 3
        WHEN '11+ years' THEN 4
    END;



USE HorizonFinancialRisk;
GO

SELECT
    loan_purpose,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct,
    ROUND(AVG(loan_amount), 2) AS average_loan_amount,
    ROUND(AVG(interest_rate), 2) AS average_interest_rate,
    ROUND(AVG(dti_ratio), 2) AS average_dti
FROM dbo.vw_loan_risk_analysis
GROUP BY loan_purpose
ORDER BY default_rate_pct DESC;



USE HorizonFinancialRisk;
GO

SELECT
    term_months,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct,
    ROUND(AVG(loan_amount), 2) AS average_loan_amount,
    ROUND(AVG(interest_rate), 2) AS average_interest_rate,
    ROUND(AVG(monthly_payment), 2) AS average_monthly_payment
FROM dbo.vw_loan_risk_analysis
GROUP BY term_months
ORDER BY term_months;







USE HorizonFinancialRisk;
GO

WITH feature_data AS
(
    SELECT
        CAST(defaulted AS FLOAT) AS y,
        v.factor,
        v.x
    FROM dbo.vw_loan_risk_analysis
    CROSS APPLY
    (
        VALUES
            ('Credit Score', CAST(credit_score AS FLOAT)),
            ('DTI Ratio', CAST(dti_ratio AS FLOAT)),
            ('Years Employed', CAST(years_employed AS FLOAT)),
            ('Annual Income', CAST(annual_income AS FLOAT)),
            ('Loan Amount', CAST(loan_amount AS FLOAT)),
            ('Interest Rate', CAST(interest_rate AS FLOAT)),
            ('Monthly Payment', CAST(monthly_payment AS FLOAT)),
            ('Term Months', CAST(term_months AS FLOAT)),
            ('Age', CAST(age AS FLOAT))
    ) AS v(factor, x)
),
correlations AS
(
    SELECT
        factor,
        (
            COUNT(*) * SUM(x * y) - SUM(x) * SUM(y)
        ) /
        NULLIF(
            SQRT(
                (COUNT(*) * SUM(x * x) - POWER(SUM(x), 2)) *
                (COUNT(*) * SUM(y * y) - POWER(SUM(y), 2))
            ),
            0
        ) AS correlation
    FROM feature_data
    GROUP BY factor
)
SELECT
    factor,
    ROUND(correlation, 3) AS correlation_with_default
FROM correlations
ORDER BY ABS(correlation) DESC;




USE HorizonFinancialRisk;
GO

SELECT
    credit_score_range,
    dti_bucket,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct
FROM dbo.vw_loan_risk_analysis
GROUP BY
    credit_score_range,
    dti_bucket
HAVING COUNT(*) >= 10
ORDER BY
    default_rate_pct DESC;






USE HorizonFinancialRisk;
GO

WITH underwriting_rules AS
(
    SELECT
        *,
        CASE
            WHEN credit_score < 600
                OR dti_ratio >= 60
                THEN 'Decline'

            WHEN credit_score < 650
                OR dti_ratio > 45
                OR years_employed < 2
                THEN 'Manual Review'

            ELSE 'Approve'
        END AS proposed_action
    FROM dbo.vw_loan_risk_analysis
)
SELECT
    proposed_action,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct,
    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_applications
FROM underwriting_rules
GROUP BY proposed_action
ORDER BY
    CASE proposed_action
        WHEN 'Decline' THEN 1
        WHEN 'Manual Review' THEN 2
        WHEN 'Approve' THEN 3
    END;



USE HorizonFinancialRisk;
GO

SELECT
    YEAR(application_date) AS application_year,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct,
    ROUND(AVG(loan_amount), 2) AS average_loan_amount,
    ROUND(AVG(interest_rate), 2) AS average_interest_rate,
    ROUND(AVG(dti_ratio), 2) AS average_dti
FROM dbo.vw_loan_risk_analysis
GROUP BY YEAR(application_date)
ORDER BY application_year;



USE HorizonFinancialRisk;
GO

SELECT
    YEAR(application_date) AS application_year,
    loan_status,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(AVG(CAST(days_delinquent AS DECIMAL(10,2))), 2)
        AS average_days_delinquent
FROM dbo.vw_loan_risk_analysis
GROUP BY
    YEAR(application_date),
    loan_status
ORDER BY
    application_year,
    loan_status;



USE HorizonFinancialRisk;
GO

-- Default risk by employment status
SELECT
    employment_status,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct,
    ROUND(AVG(annual_income), 2) AS average_income,
    ROUND(AVG(credit_score), 2) AS average_credit_score
FROM dbo.vw_loan_risk_analysis
GROUP BY employment_status
ORDER BY default_rate_pct DESC;


-- Default risk by home ownership
SELECT
    home_ownership,
    COUNT(*) AS total_loans,
    SUM(defaulted) AS defaulted_loans,
    ROUND(
        100.0 * SUM(defaulted) / COUNT(*),
        2
    ) AS default_rate_pct,
    ROUND(AVG(dti_ratio), 2) AS average_dti,
    ROUND(AVG(credit_score), 2) AS average_credit_score
FROM dbo.vw_loan_risk_analysis
GROUP BY home_ownership
ORDER BY default_rate_pct DESC;



USE HorizonFinancialRisk;
GO

CREATE OR ALTER VIEW dbo.vw_underwriting_decisions AS
SELECT
    r.*,

    CASE
        WHEN credit_score < 600 THEN 'High Credit Risk'
        WHEN credit_score < 650 THEN 'Moderate Credit Risk'
        ELSE 'Acceptable Credit'
    END AS credit_risk_flag,

    CASE
        WHEN dti_ratio >= 60 THEN 'Critical DTI'
        WHEN dti_ratio > 45 THEN 'High DTI'
        ELSE 'Acceptable DTI'
    END AS dti_risk_flag,

    CASE
        WHEN years_employed < 2 THEN 'Short Employment'
        ELSE 'Stable Employment'
    END AS employment_risk_flag,

    CASE
        WHEN credit_score < 600
            OR dti_ratio >= 60
            THEN 'Decline'

        WHEN credit_score < 650
            OR dti_ratio > 45
            OR years_employed < 2
            THEN 'Manual Review'

        ELSE 'Approve'
    END AS proposed_action

FROM dbo.vw_loan_risk_analysis AS r;
GO

SELECT TOP 10
    loan_id,
    borrower_id,
    credit_score,
    dti_ratio,
    years_employed,
    credit_risk_flag,
    dti_risk_flag,
    employment_risk_flag,
    proposed_action
FROM dbo.vw_underwriting_decisions;