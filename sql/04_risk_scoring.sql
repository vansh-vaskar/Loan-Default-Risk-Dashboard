USE loan_default_risk;


CREATE OR REPLACE VIEW vw_risk_scoring AS	
SELECT 
	*,
	CASE
		WHEN calculated_lti >= 0.30 THEN 1
		ELSE 0
	END
	+
	CASE
		WHEN cb_person_default_on_file = 'Y' THEN 1
		ELSE 0
	END AS risk_score
FROM vw_loan_segments;


CREATE OR REPLACE VIEW vw_loan_dashboard AS
SELECT
	*,
    CASE
		WHEN risk_score = 2 THEN 'High'
        WHEN risk_score = 1 THEN 'Medium'
        ELSE 'Low'
	END AS risk_category,
    CASE
		WHEN risk_score = 2 THEN 'Priority Review'
        WHEN risk_score = 1 THEN 'Secondary Review'
        ELSE 'Standard Review'
	END AS review_priority
FROM vw_risk_scoring;


SELECT
	risk_score,
    risk_category,
    review_priority,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaulted_loans,
    ROUND(AVG(loan_status) * 100, 2) AS default_rate
FROM vw_loan_dashboard
GROUP BY risk_score, risk_category, review_priority
ORDER BY risk_score DESC;


SELECT *
FROM vw_loan_dashboard;
