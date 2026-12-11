-- ============================================================================
-- PROJECT: Credit Risk & Loan Default Analysis (SQLite / Relational SQL)
-- TABLES:  borrowers, loans, credit_history
-- ============================================================================

-- QUERY 1: Portfolio Executive KPIs & Capital at Risk
SELECT 
    COUNT(loan_id) AS total_loans,
    ROUND(SUM(loan_amnt), 2) AS total_principal_disbursed,
    ROUND(AVG(loan_amnt), 2) AS avg_loan_size,
    ROUND(AVG(loan_int_rate), 2) AS avg_interest_rate_pct,
    SUM(loan_status) AS defaulted_loans,
    ROUND(100.0 * SUM(loan_status) / COUNT(loan_id), 2) AS overall_default_rate_pct,
    ROUND(SUM(CASE WHEN loan_status = 1 THEN loan_amnt ELSE 0 END), 2) AS total_capital_at_risk
FROM loans;

-- QUERY 2: Default Rate & Interest Pricing by Credit Grade (A-G)
SELECT 
    loan_grade,
    COUNT(loan_id) AS total_loans,
    ROUND(AVG(loan_int_rate), 2) AS avg_interest_rate,
    ROUND(AVG(loan_amnt), 2) AS avg_loan_amount,
    SUM(loan_status) AS total_defaults,
    ROUND(100.0 * SUM(loan_status) / COUNT(loan_id), 2) AS default_rate_pct
FROM loans
GROUP BY loan_grade
ORDER BY loan_grade ASC;

-- QUERY 3: Default Rate by Home Ownership (Multi-Table INNER JOIN)
SELECT 
    b.person_home_ownership AS home_ownership,
    COUNT(l.loan_id) AS total_loans,
    ROUND(AVG(b.person_income), 2) AS avg_annual_income,
    ROUND(AVG(l.loan_amnt), 2) AS avg_loan_amount,
    SUM(l.loan_status) AS total_defaults,
    ROUND(100.0 * SUM(l.loan_status) / COUNT(l.loan_id), 2) AS default_rate_pct
FROM loans l
INNER JOIN borrowers b 
    ON l.borrower_id = b.borrower_id
GROUP BY b.person_home_ownership
ORDER BY default_rate_pct DESC;

-- QUERY 4: Debt-to-Income Stress & Prior Bureau Default Matrix
SELECT 
    CASE 
        WHEN l.loan_percent_income < 0.15 THEN '1. Low Burden (<15%)'
        WHEN l.loan_percent_income BETWEEN 0.15 AND 0.29 THEN '2. Moderate Burden (15-29%)'
        WHEN l.loan_percent_income BETWEEN 0.30 AND 0.44 THEN '3. High Burden (30-44%)'
        ELSE '4. Critical Stress (>=45%)'
    END AS dti_risk_tier,
    ch.cb_person_default_on_file AS prior_bureau_default,
    COUNT(l.loan_id) AS total_loans,
    ROUND(AVG(l.loan_int_rate), 2) AS avg_interest_rate,
    SUM(l.loan_status) AS total_defaults,
    ROUND(100.0 * SUM(l.loan_status) / COUNT(l.loan_id), 2) AS default_rate_pct
FROM loans l
INNER JOIN credit_history ch 
    ON l.borrower_id = ch.borrower_id
GROUP BY dti_risk_tier, ch.cb_person_default_on_file
ORDER BY dti_risk_tier ASC, ch.cb_person_default_on_file ASC;

-- QUERY 5: Loan Intent Risk Ranking & Share of Total Losses (CTE + Window Functions)
WITH intent_summary AS (
    SELECT 
        l.loan_intent,
        COUNT(l.loan_id) AS total_loans,
        ROUND(SUM(l.loan_amnt), 2) AS total_disbursed,
        SUM(l.loan_status) AS defaulted_loans,
        ROUND(100.0 * SUM(l.loan_status) / COUNT(l.loan_id), 2) AS default_rate_pct,
        ROUND(SUM(CASE WHEN l.loan_status = 1 THEN l.loan_amnt ELSE 0 END), 2) AS capital_lost
    FROM loans l
    GROUP BY l.loan_intent
)
SELECT 
    RANK() OVER (ORDER BY default_rate_pct DESC) AS risk_rank,
    loan_intent,
    total_loans,
    total_disbursed,
    defaulted_loans,
    default_rate_pct,
    capital_lost,
    ROUND(100.0 * capital_lost / SUM(capital_lost) OVER (), 2) AS pct_of_total_credit_losses
FROM intent_summary
ORDER BY risk_rank ASC;

-- QUERY 6: Borrower Income Quartile Segmentation (NTILE Window Function)
WITH borrower_quartiles AS (
    SELECT 
        b.borrower_id,
        b.person_income,
        l.loan_amnt,
        l.loan_int_rate,
        l.loan_status,
        NTILE(4) OVER (ORDER BY b.person_income ASC) AS income_quartile
    FROM borrowers b
    INNER JOIN loans l 
        ON b.borrower_id = l.borrower_id
)
SELECT 
    income_quartile,
    CASE income_quartile
        WHEN 1 THEN 'Q1: Lowest Income 25%'
        WHEN 2 THEN 'Q2: Lower-Middle 25%'
        WHEN 3 THEN 'Q3: Upper-Middle 25%'
        WHEN 4 THEN 'Q4: Highest Income 25%'
    END AS income_segment,
    COUNT(borrower_id) AS borrower_count,
    ROUND(MIN(person_income), 2) AS min_income,
    ROUND(MAX(person_income), 2) AS max_income,
    ROUND(AVG(loan_amnt), 2) AS avg_loan_size,
    ROUND(100.0 * SUM(loan_status) / COUNT(borrower_id), 2) AS default_rate_pct
FROM borrower_quartiles
GROUP BY income_quartile
ORDER BY income_quartile ASC;
