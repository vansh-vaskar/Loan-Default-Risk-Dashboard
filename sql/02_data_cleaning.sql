USE loan_default_risk;

USE loan_default_risk;

SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(NULLIF(TRIM(person_age), '')) AS missing_age,
    COUNT(*) - COUNT(NULLIF(TRIM(person_income), '')) AS missing_income,
    COUNT(*) - COUNT(NULLIF(TRIM(person_home_ownership), '')) AS missing_home_ownership,
    COUNT(*) - COUNT(NULLIF(TRIM(person_emp_length), '')) AS missing_employment,
    COUNT(*) - COUNT(NULLIF(TRIM(loan_intent), '')) AS missing_loan_intent,
    COUNT(*) - COUNT(NULLIF(TRIM(loan_grade), '')) AS missing_grade,
    COUNT(*) - COUNT(NULLIF(TRIM(loan_amnt), '')) AS missing_amount,
    COUNT(*) - COUNT(NULLIF(TRIM(loan_int_rate), '')) AS missing_interest_rate,
    COUNT(*) - COUNT(NULLIF(TRIM(loan_status), '')) AS missing_status,
    COUNT(*) - COUNT(NULLIF(TRIM(loan_percent_income), '')) AS missing_lti,
    COUNT(*) - COUNT(NULLIF(TRIM(cb_person_default_on_file), '')) AS missing_previous_default,
    COUNT(*) - COUNT(NULLIF(TRIM(cb_person_cred_hist_length), '')) AS missing_credit_history
FROM loans_raw;


SELECT
    COUNT(*) AS duplicate_groups,
    COALESCE(SUM(record_count - 1), 0) AS extra_duplicate_rows
FROM (
    SELECT
        person_age,
        person_income,
        person_home_ownership,
        person_emp_length,
        loan_intent,
        loan_grade,
        loan_amnt,
        loan_int_rate,
        loan_status,
        loan_percent_income,
        cb_person_default_on_file,
        cb_person_cred_hist_length,
        COUNT(*) AS record_count
    FROM loans_raw
    GROUP BY
        person_age,
        person_income,
        person_home_ownership,
        person_emp_length,
        loan_intent,
        loan_grade,
        loan_amnt,
        loan_int_rate,
        loan_status,
        loan_percent_income,
        cb_person_default_on_file,
        cb_person_cred_hist_length
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT
    SUM(TRIM(person_age) NOT REGEXP '^[0-9]+$'
        AND TRIM(person_age) <> '') AS invalid_age,

    SUM(TRIM(person_income) NOT REGEXP '^[0-9]+([.][0-9]{1,2})?$'
        AND TRIM(person_income) <> '') AS invalid_income,

    SUM(TRIM(person_emp_length) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
        AND TRIM(person_emp_length) <> '') AS invalid_employment,

    SUM(TRIM(loan_amnt) NOT REGEXP '^[0-9]+([.][0-9]{1,2})?$'
        AND TRIM(loan_amnt) <> '') AS invalid_amount,

    SUM(TRIM(loan_int_rate) NOT REGEXP '^[0-9]+([.][0-9]{1,2})?$'
        AND TRIM(loan_int_rate) <> '') AS invalid_interest,

    SUM(TRIM(loan_percent_income) NOT REGEXP '^[0-9]+([.][0-9]{1,2})?$'
        AND TRIM(loan_percent_income) <> '') AS invalid_lti,

    SUM(TRIM(cb_person_cred_hist_length) NOT REGEXP '^[0-9]+([.][0-9]+)?$'
        AND TRIM(cb_person_cred_hist_length) <> '') AS invalid_history

FROM loans_raw;

SELECT
    MIN(CAST(person_age AS UNSIGNED)) AS min_age,
    MAX(CAST(person_age AS UNSIGNED)) AS max_age,

    MIN(CAST(person_income AS UNSIGNED)) AS min_income,
    MAX(CAST(person_income AS UNSIGNED)) AS max_income,

    MIN(CAST(NULLIF(TRIM(person_emp_length), '') AS DECIMAL(10,2))) AS min_employment,
    MAX(CAST(NULLIF(TRIM(person_emp_length), '') AS DECIMAL(10,2))) AS max_employment,

    MIN(CAST(loan_amnt AS UNSIGNED)) AS min_loan,
    MAX(CAST(loan_amnt AS UNSIGNED)) AS max_loan,

    MIN(CAST(NULLIF(TRIM(loan_int_rate), '') AS DECIMAL(10,2))) AS min_interest,
    MAX(CAST(NULLIF(TRIM(loan_int_rate), '') AS DECIMAL(10,2))) AS max_interest,

    MIN(CAST(loan_percent_income AS DECIMAL(10,4))) AS min_lti,
    MAX(CAST(loan_percent_income AS DECIMAL(10,4))) AS max_lti,

    MIN(CAST(cb_person_cred_hist_length AS UNSIGNED)) AS min_credit_history,
    MAX(CAST(cb_person_cred_hist_length AS UNSIGNED)) AS max_credit_history

FROM loans_raw;

SELECT
    'Home Ownership' AS category,
    person_home_ownership AS category_value,
    COUNT(*) AS total_records
FROM loans_raw
GROUP BY person_home_ownership

UNION ALL

SELECT
    'Loan Intent',
    loan_intent,
    COUNT(*)
FROM loans_raw
GROUP BY loan_intent

UNION ALL

SELECT
    'Loan Grade',
    loan_grade,
    COUNT(*)
FROM loans_raw
GROUP BY loan_grade

UNION ALL

SELECT
    'Previous Default',
    cb_person_default_on_file,
    COUNT(*)
FROM loans_raw
GROUP BY cb_person_default_on_file

ORDER BY category, total_records DESC;


WITH numeric_loans AS (
    SELECT
        CAST(NULLIF(TRIM(person_age), '') AS UNSIGNED) AS age,
        CAST(NULLIF(TRIM(person_income), '') AS UNSIGNED) AS income,
        CAST(NULLIF(TRIM(person_emp_length), '') AS DECIMAL(10,2)) AS employment,
        CAST(NULLIF(TRIM(loan_amnt), '') AS UNSIGNED) AS loan_amount,
        CAST(NULLIF(TRIM(loan_percent_income), '') AS DECIMAL(10,4)) AS lti,
        CAST(NULLIF(TRIM(cb_person_cred_hist_length), '') AS UNSIGNED) AS credit_history
    FROM loans_raw
)

SELECT
    SUM(age > 100) AS age_above_100,
    
    SUM(age < 18) AS age_below_18,

    SUM(employment > age) AS employment_exceeds_age,
    
    SUM(employment > age - 14) AS employment_before_14,

    SUM(credit_history > age) AS credit_history_exceeds_age,

    SUM(income = 0) AS zero_income,

    SUM(loan_amount = 0) AS zero_loan_amount,

    SUM(lti > 1) AS lti_above_100_percent,

    SUM(
        ABS(lti - loan_amount / NULLIF(income, 0)) > 0.0051
    ) AS inconsistent_lti

FROM numeric_loans;


SELECT
    person_income,
    loan_amnt,
    loan_percent_income AS reported_lti,

    ROUND(
        loan_amnt / NULLIF(person_income, 0),
        4
    ) AS calculated_lti,

    ROUND(
        ABS(
            loan_percent_income -
            (loan_amnt / NULLIF(person_income, 0))
        ),
        4
    ) AS difference_lti

FROM loans_raw

WHERE ABS(
    loan_percent_income -
    (loan_amnt / NULLIF(person_income, 0))
) > 0.0051

ORDER BY difference_lti DESC

LIMIT 15;


CREATE TABLE loans_clean (
    loan_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    person_age TINYINT UNSIGNED,
    person_income DECIMAL(15,2),
    person_home_ownership VARCHAR(20),
    person_emp_length DECIMAL(5,2),

    loan_intent VARCHAR(30),
    loan_grade CHAR(1),
    loan_amnt DECIMAL(12,2),
    loan_int_rate DECIMAL(5,2),
    loan_status TINYINT UNSIGNED,

    reported_lti DECIMAL(8,4),
    calculated_lti DECIMAL(10,6),

    cb_person_default_on_file CHAR(1),
    cb_person_cred_hist_length DECIMAL(5,2),

    age_outlier_flag TINYINT,
    employment_missing_flag TINYINT,
    employment_invalid_flag TINYINT,
    interest_missing_flag TINYINT,
    lti_mismatch_flag TINYINT,
    duplicate_group_flag TINYINT
);


INSERT INTO loans_clean (
    person_age,
    person_income,
    person_home_ownership,
    person_emp_length,
    loan_intent,
    loan_grade,
    loan_amnt,
    loan_int_rate,
    loan_status,
    reported_lti,
    calculated_lti,
    cb_person_default_on_file,
    cb_person_cred_hist_length,
    age_outlier_flag,
    employment_missing_flag,
    employment_invalid_flag,
    interest_missing_flag,
    lti_mismatch_flag,
    duplicate_group_flag
)

WITH typed_loans AS (
    SELECT
        CAST(TRIM(person_age) AS UNSIGNED) AS age,
        CAST(TRIM(person_income) AS DECIMAL(15,2)) AS income,
        UPPER(TRIM(person_home_ownership)) AS home_ownership,
        CAST(NULLIF(TRIM(person_emp_length), '') AS DECIMAL(5,2)) AS employment,
        UPPER(TRIM(loan_intent)) AS intent,
        UPPER(TRIM(loan_grade)) AS grade,
        CAST(TRIM(loan_amnt) AS DECIMAL(12,2)) AS amount,
        CAST(NULLIF(TRIM(loan_int_rate), '') AS DECIMAL(5,2)) AS interest_rate,
        CAST(TRIM(loan_status) AS UNSIGNED) AS loan_outcome,
        CAST(TRIM(loan_percent_income) AS DECIMAL(8,4)) AS original_lti,
        UPPER(TRIM(cb_person_default_on_file)) AS previous_default,
        CAST(TRIM(cb_person_cred_hist_length) AS DECIMAL(5,2)) AS credit_history,

        COUNT(*) OVER (
            PARTITION BY
                person_age,
                person_income,
                person_home_ownership,
                person_emp_length,
                loan_intent,
                loan_grade,
                loan_amnt,
                loan_int_rate,
                loan_status,
                loan_percent_income,
                cb_person_default_on_file,
                cb_person_cred_hist_length
        ) AS matching_records

    FROM loans_raw
)

SELECT
    CASE
        WHEN age > 100 THEN NULL
        ELSE age
    END,

    income,

    home_ownership,

    CASE
        WHEN employment > age THEN NULL
        ELSE employment
    END,

    intent,

    grade,

    amount,

    interest_rate,

    loan_outcome,

    original_lti,

    ROUND(amount / NULLIF(income, 0), 6),

    previous_default,

    credit_history,

    CASE
        WHEN age > 100 THEN 1
        ELSE 0
    END,

    CASE
        WHEN employment IS NULL THEN 1
        ELSE 0
    END,

    CASE
        WHEN employment > age THEN 1
        ELSE 0
    END,

    CASE
        WHEN interest_rate IS NULL THEN 1
        ELSE 0
    END,

    CASE
        WHEN ABS(
            original_lti - amount / NULLIF(income, 0)
        ) > 0.0051 THEN 1
        ELSE 0
    END,

    CASE
        WHEN matching_records > 1 THEN 1
        ELSE 0
    END

FROM typed_loans;


SELECT
    (SELECT COUNT(*) FROM loans_raw) AS raw_records,
    (SELECT COUNT(*) FROM loans_clean) AS clean_records,
    (SELECT COUNT(*) FROM loans_raw) - (SELECT COUNT(*) FROM loans_clean) AS records_removed;
	
        
SELECT
    SUM(age_outlier_flag) AS age_outliers,
    SUM(employment_missing_flag) AS missing_employment,
    SUM(employment_invalid_flag) AS invalid_employment,
    SUM(interest_missing_flag) AS missing_interest,
    SUM(lti_mismatch_flag) AS lti_mismatches,
    SUM(duplicate_group_flag) AS matching_records
FROM loans_clean;


SELECT
    MIN(person_age) AS minimum_age,
    MAX(person_age) AS maximum_age,

    MAX(person_emp_length) AS maximum_employment,

    SUM(person_age IS NULL) AS null_ages,

    SUM(person_emp_length IS NULL) AS null_employment,

    SUM(loan_int_rate IS NULL) AS null_interest,

    SUM(person_emp_length > person_age) AS impossible_employment,

    COUNT(DISTINCT loan_id) AS unique_record_ids

FROM loans_clean;


SELECT
    COUNT(*) AS total_loans,
    SUM(loan_status) AS status_1_loans,
    COUNT(*) - SUM(loan_status) AS status_0_loans,
    ROUND(AVG(loan_status) * 100, 2) AS status_1_rate
FROM loans_clean;


SELECT *
FROM loans_clean
LIMIT 10;


SELECT
	COUNT(*) AS total_mismatches,
    SUM(calculated_lti > reported_lti) AS understated_lti,
    SUM(calculated_lti < reported_lti) AS overstated_lti,
    ROUND(AVG(ABS(calculated_lti - reported_lti)) * 100, 2) AS avg_difference,
    ROUND(MAX(ABS(calculated_lti - reported_lti)) * 100, 2) AS max_difference
FROM loans_clean
WHERE lti_mismatch_flag = 1;
