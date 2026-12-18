CREATE DATABASE loan_default_risk;

USE loan_default_risk;

CREATE TABLE loans_raw (
	person_age VARCHAR(50),
    person_income VARCHAR(50),
    person_home_ownership VARCHAR(50),
    person_emp_length VARCHAR(50),
    loan_intent VARCHAR(50),
    loan_grade VARCHAR(50),
    loan_amnt VARCHAR(50),
    loan_int_rate VARCHAR(50),
    loan_status VARCHAR(50),
    loan_percent_income VARCHAR(50),
    cb_person_default_on_file VARCHAR(50),
    cb_person_cred_hist_length VARCHAR(50)
);

SELECT COUNT(*) AS total_records
FROM loans_raw;

SELECT *
FROM loans_raw
LIMIT 10;

SELECT
	loan_status,
    COUNT(*) as total_loans
FROM loans_raw
GROUP BY loan_status;

DESCRIBE loans_raw;
