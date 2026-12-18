USE loan_default_risk;


SELECT
	COUNT(*) AS total_loans,
    
    SUM(loan_amnt) AS total_loan_amount,
    
    ROUND(AVG(loan_amnt), 2) AS avg_loan_amount,
    
    SUM(loan_status) AS defaulted_loans,
    
    COUNT(*) - SUM(loan_status) AS non_defaulted_loans,
    
    ROUND(AVG(loan_status) * 100, 2) AS default_rate,
    
    SUM(
		CASE
			WHEN loan_status = 1 THEN loan_amnt
            ELSE 0
		END
	) AS defaulted_loan_amount,
    
    ROUND(AVG(loan_int_rate), 2) AS avg_interest_rate,
    
    ROUND(AVG(calculated_lti) * 100, 2) AS avg_lti_pct
    
FROM loans_clean;


CREATE OR REPLACE VIEW vw_loan_segments AS

SELECT
	*,
    
    CASE
		WHEN person_income < 25000 THEN '01. Below 25K'
        WHEN person_income < 50000 THEN '02. 25K-50K'
        WHEN person_income < 75000 THEN '03. 50K-75K'
        WHEN person_income < 100000 THEN '04. 75K-100K'
        WHEN person_income < 150000 THEN '05. 100K-150K'
        ELSE '06. 150K+'
	END AS income_bracket,
    
     CASE
        WHEN person_emp_length IS NULL THEN '06. Unknown'
        WHEN person_emp_length < 1 THEN '01. Below 1 year'
        WHEN person_emp_length < 3 THEN '02. 1-3 years'
        WHEN person_emp_length < 5 THEN '03. 3-5 years'
        WHEN person_emp_length < 10 THEN '04. 5-10 years'
        ELSE '05. 10+ years'
    END AS employment_bracket,

    CASE
        WHEN calculated_lti < 0.10 THEN '01. Below 10%'
        WHEN calculated_lti < 0.20 THEN '02. 10-20%'
        WHEN calculated_lti < 0.30 THEN '03. 20-30%'
        WHEN calculated_lti < 0.40 THEN '04. 30-40%'
        WHEN calculated_lti < 0.50 THEN '05. 40-50%'
        ELSE '06. 50%+'
    END AS lti_bracket,

    CASE
        WHEN cb_person_cred_hist_length < 5 THEN '01. Below 5 years'
        WHEN cb_person_cred_hist_length < 10 THEN '02. 5-10 years'
        WHEN cb_person_cred_hist_length < 15 THEN '03. 10-15 years'
        WHEN cb_person_cred_hist_length < 20 THEN '04. 15-20 years'
        ELSE '05. 20+ years'
    END AS credit_history_bracket,

    CASE
        WHEN loan_amnt < 5000 THEN '01. Below 5K'
        WHEN loan_amnt < 10000 THEN '02. 5K-10K'
        WHEN loan_amnt < 15000 THEN '03. 10K-15K'
        WHEN loan_amnt < 20000 THEN '04. 15K-20K'
        WHEN loan_amnt < 25000 THEN '05. 20K-25K'
        ELSE '06. 25K+'
    END AS loan_amount_bracket

FROM loans_clean;


SELECT *
FROM vw_loan_segments
LIMIT 10;


SELECT
	income_bracket,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate,
    ROUND(AVG(loan_amnt), 2) AS avg_loan_amount,
    ROUND(AVG(calculated_lti) * 100, 2) AS avg_lti_pct
FROM vw_loan_segments
GROUP BY income_bracket
ORDER BY income_bracket;


SELECT
	loan_intent,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate,
    SUM(loan_amnt) AS total_loan_amount,
    SUM(
		CASE
			WHEN loan_status = 1 THEN loan_amnt
            ELSE 0
		END
	) AS defaulted_loan_amount
FROM vw_loan_segments
GROUP BY loan_intent
ORDER BY default_rate DESC;


SELECT
	employment_bracket,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate,
    ROUND(AVG(person_income), 2) AS avg_income,
    ROUND(AVG(calculated_lti) * 100, 2) AS avg_lti_pct
FROM vw_loan_segments
GROUP BY employment_bracket
ORDER BY employment_bracket;


SELECT
	lti_bracket,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate,
    ROUND(AVG(person_income), 2) AS avg_income,
    ROUND(AVG(loan_amnt), 2) AS avg_loan_amount
FROM vw_loan_segments
GROUP BY lti_bracket
ORDER BY lti_bracket;

SELECT
	cb_person_default_on_file AS previous_default,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate,
    ROUND(AVG(loan_int_rate), 2) AS avg_interest_rate
FROM vw_loan_segments
GROUP BY cb_person_default_on_file
ORDER BY default_rate DESC;

SELECT
	credit_history_bracket,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate
FROM vw_loan_segments
GROUP BY credit_history_bracket
ORDER BY credit_history_bracket;


SELECT
	loan_grade,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate,
    ROUND(AVG(loan_int_rate), 2) AS avg_interest_rate,
    ROUND(AVG(loan_amnt), 2) AS avg_loan_amount
FROM vw_loan_segments
GROUP BY loan_grade
ORDER BY loan_grade;


SELECT
	person_home_ownership,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate,
    ROUND(AVG(person_income), 2) AS avg_income,
    ROUND(AVG(calculated_lti) * 100, 2) AS avg_lti_pct
FROM vw_loan_segments
GROUP BY person_home_ownership
ORDER BY default_rate DESC;


SELECT
	income_bracket,
    lti_bracket,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate
FROM vw_loan_segments
GROUP BY income_bracket, lti_bracket
HAVING COUNT(*) >= 100
ORDER BY default_rate DESC;


WITH portfolio AS (
    SELECT AVG(loan_status) AS portfolio_default_rate
    FROM vw_loan_segments
)
SELECT
    l.lti_bracket,
    COUNT(*) AS total_loans,
    ROUND(AVG(l.loan_status) * 100, 2) AS segment_default_rate,
    ROUND(p.portfolio_default_rate * 100, 2) AS portfolio_default_rate,
    ROUND(
        AVG(l.loan_status) /
        NULLIF(p.portfolio_default_rate, 0),
        2
    ) AS risk_lift
FROM vw_loan_segments l
CROSS JOIN portfolio p
GROUP BY l.lti_bracket, p.portfolio_default_rate
ORDER BY risk_lift DESC;
