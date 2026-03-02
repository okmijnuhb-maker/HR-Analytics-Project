CREATE DATABASE IF NOT EXISTS hr_project;
USE hr_project;

CREATE TABLE hr_data (
    Age                      INT,
    Attrition                VARCHAR(5),
    BusinessTravel           VARCHAR(30),
    DailyRate                INT,
    Department               VARCHAR(50),
    DistanceFromHome         INT,
    Education                INT,
    EducationField           VARCHAR(50),
    EmployeeCount            INT,
    EmployeeNumber           INT PRIMARY KEY,
    EnvironmentSatisfaction  INT,
    Gender                   VARCHAR(10),
    HourlyRate               INT,
    JobInvolvement           INT,
    JobLevel                 INT,
    JobRole                  VARCHAR(50),
    JobSatisfaction          INT,
    MaritalStatus            VARCHAR(20),
    MonthlyIncome            INT,
    MonthlyRate              INT,
    NumCompaniesWorked       INT,
    Over18                   VARCHAR(5),
    OverTime                 VARCHAR(5),
    PercentSalaryHike        INT,
    PerformanceRating        INT,
    RelationshipSatisfaction INT,
    StandardHours            INT,
    StockOptionLevel         INT,
    TotalWorkingYears        INT,
    TrainingTimesLastYear    INT,
    WorkLifeBalance          INT,
    YearsAtCompany           INT,
    YearsInCurrentRole       INT,
    YearsSinceLastPromotion  INT,
    YearsWithCurrManager     INT
);

SELECT COUNT(*) AS total_employees FROM hr_data;
-- -------------------------------------------------------------------------------------------------------------

-- DATA PREPARARTION
-- -----------------------------------------------------------------------------------------------------------
-- A. INSPECT THE DATA
SELECT * FROM hr_data LIMIT 10;
SELECT COUNT(*) AS total_rows FROM hr_data;
DESCRIBE hr_data;

-- B. CHECK FOR NULL VALUES
SELECT
    SUM(CASE WHEN Age IS NULL THEN 1 ELSE 0 END)                    AS null_age,
    SUM(CASE WHEN Attrition IS NULL THEN 1 ELSE 0 END)              AS null_attrition,
    SUM(CASE WHEN Department IS NULL THEN 1 ELSE 0 END)             AS null_department,
    SUM(CASE WHEN MonthlyIncome IS NULL THEN 1 ELSE 0 END)          AS null_monthly_income,
    SUM(CASE WHEN JobRole IS NULL THEN 1 ELSE 0 END)                AS null_jobrole,
    SUM(CASE WHEN JobSatisfaction IS NULL THEN 1 ELSE 0 END)        AS null_job_satisfaction,
    SUM(CASE WHEN YearsAtCompany IS NULL THEN 1 ELSE 0 END)         AS null_years_at_company,
    SUM(CASE WHEN OverTime IS NULL THEN 1 ELSE 0 END)               AS null_overtime,
    SUM(CASE WHEN PerformanceRating IS NULL THEN 1 ELSE 0 END)      AS null_performance,
    SUM(CASE WHEN TotalWorkingYears IS NULL THEN 1 ELSE 0 END)      AS null_total_working_yrs,
    SUM(CASE WHEN YearsSinceLastPromotion IS NULL THEN 1 ELSE 0 END) AS null_yrs_since_promo
FROM hr_data;

-- C. CHECK FOR DUPLICATES
SELECT
    EmployeeNumber,
    COUNT(*) AS occurrence
FROM hr_data
GROUP BY EmployeeNumber
HAVING COUNT(*) > 1;

-- D. VALIDATE DATA RANGES
SELECT COUNT(*) AS invalid_age FROM hr_data WHERE Age < 18 OR Age > 65;
SELECT COUNT(*) AS invalid_income FROM hr_data WHERE MonthlyIncome <= 0;
SELECT COUNT(*) AS invalid_satisfaction FROM hr_data WHERE JobSatisfaction NOT IN (0,1,2,3,4);
SELECT COUNT(*) AS logic_error FROM hr_data WHERE YearsAtCompany > TotalWorkingYears;
SELECT COUNT(*) AS invalid_wlb FROM hr_data WHERE WorkLifeBalance NOT IN (1,2,3,4);

-- E. CHECK TEXT CONSISTENCY
SELECT DISTINCT Gender FROM hr_data;
SELECT DISTINCT Attrition FROM hr_data;
SELECT DISTINCT OverTime FROM hr_data;
SELECT DISTINCT Department FROM hr_data;
SELECT DISTINCT JobRole FROM hr_data;

-- F. STANDARDISE TEXT VALUES

SET SQL_SAFE_UPDATES = 0;
UPDATE hr_data SET Gender = 'Male'   WHERE LOWER(TRIM(Gender)) IN ('male','m');
UPDATE hr_data SET Gender = 'Female' WHERE LOWER(TRIM(Gender)) IN ('female','f');
UPDATE hr_data SET Attrition = 'Yes' WHERE LOWER(TRIM(Attrition)) IN ('yes','y','1');
UPDATE hr_data SET Attrition = 'No'  WHERE LOWER(TRIM(Attrition)) IN ('no','n','0');
UPDATE hr_data SET OverTime = 'Yes'  WHERE LOWER(TRIM(OverTime)) IN ('yes','y','1');
UPDATE hr_data SET OverTime = 'No'   WHERE LOWER(TRIM(OverTime)) IN ('no','n','0');

-- TRIM SPACES FROM ALL TEXT COLUMNS
UPDATE hr_data SET
    Department     = TRIM(Department),
    JobRole        = TRIM(JobRole),
    Gender         = TRIM(Gender),
    Attrition      = TRIM(Attrition),
    OverTime       = TRIM(OverTime),
    MaritalStatus  = TRIM(MaritalStatus),
    EducationField = TRIM(EducationField),
    BusinessTravel = TRIM(BusinessTravel);

-- G. ADD DERIVED COLUMNS
SET SQL_SAFE_UPDATES = 0;

ALTER TABLE hr_data ADD COLUMN AgeGroup VARCHAR(20);
UPDATE hr_data SET AgeGroup = CASE
    WHEN Age BETWEEN 18 AND 25 THEN '18-25'
    WHEN Age BETWEEN 26 AND 35 THEN '26-35'
    WHEN Age BETWEEN 36 AND 45 THEN '36-45'
    WHEN Age BETWEEN 46 AND 55 THEN '46-55'
    ELSE '56+'
END;

ALTER TABLE hr_data ADD COLUMN IncomeBand VARCHAR(15);
UPDATE hr_data SET IncomeBand = CASE
    WHEN MonthlyIncome >= 10000 THEN 'High'
    WHEN MonthlyIncome BETWEEN 5000 AND 9999 THEN 'Mid'
    ELSE 'Low'
END;
SET SQL_SAFE_UPDATES = 0;

-- Fix column size first
ALTER TABLE hr_data MODIFY COLUMN TenureBand VARCHAR(30);

-- Now fill the values
UPDATE hr_data SET TenureBand = CASE
    WHEN YearsAtCompany <= 2  THEN 'New (0-2 yrs)'
    WHEN YearsAtCompany <= 5  THEN 'Growing (3-5 yrs)'
    WHEN YearsAtCompany <= 10 THEN 'Experienced (6-10 yrs)'
    ELSE 'Veteran (10+ yrs)'
END;

SET SQL_SAFE_UPDATES = 1;

-- Verify all 3 derived columns
SELECT AgeGroup, IncomeBand, TenureBand FROM hr_data LIMIT 10;

-- H. FINAL CLEAN CHECK
SELECT
    COUNT(*)                                                AS total_employees,
    COUNT(DISTINCT Department)                              AS departments,
    COUNT(DISTINCT JobRole)                                 AS job_roles,
    MIN(Age)                                                AS youngest,
    MAX(Age)                                                AS oldest,
    MIN(MonthlyIncome)                                      AS min_income,
    MAX(MonthlyIncome)                                      AS max_income,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)     AS total_attrition
FROM hr_data;


ALTER TABLE hr_data DROP COLUMN EmployeeCount;
ALTER TABLE hr_data DROP COLUMN Over18;
ALTER TABLE hr_data DROP COLUMN StandardHours;
-- ---------------------------------------------------------------------------------------------------------
-- EXPLORATORY ANALYSIS

-- 1.1 Overall headcount and attrition rate
SELECT
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS total_attrition,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_rate_pct
FROM hr_data;

-- 1.2 Attrition breakdown by Department
SELECT
    Department,
    COUNT(*) AS total,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS left_company,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_pct
FROM hr_data
GROUP BY Department
ORDER BY attrition_pct DESC;

-- 1.3 Average monthly income by Job Role
SELECT
    JobRole,
    COUNT(*) AS headcount,
    ROUND(AVG(MonthlyIncome), 2) AS avg_monthly_income,
    MIN(MonthlyIncome) AS min_income,
    MAX(MonthlyIncome) AS max_income
FROM hr_data
GROUP BY JobRole
ORDER BY avg_monthly_income DESC;

-- -----------------------------------------------------------------------------------
--  WINDOWS FUNCTION

-- 2.1 Rank employees by income within each Department
SELECT
    EmployeeNumber,
    Department,
    JobRole,
    MonthlyIncome,
    RANK() OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC) AS income_rank_in_dept,
    DENSE_RANK() OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC) AS dense_rank_in_dept,
    NTILE(4) OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC) AS income_quartile
FROM hr_data;

-- 2.2 Running total of income within each Department
SELECT
    EmployeeNumber,
    Department,
    MonthlyIncome,
    SUM(MonthlyIncome) OVER (
        PARTITION BY Department
        ORDER BY MonthlyIncome
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_income
FROM hr_data
ORDER BY Department, MonthlyIncome;

-- 2.3 Salary gap between employees in same Job Role
SELECT
    EmployeeNumber,
    JobRole,
    MonthlyIncome,
    LAG(MonthlyIncome) OVER (PARTITION BY JobRole ORDER BY MonthlyIncome) AS prev_employee_income,
    MonthlyIncome - LAG(MonthlyIncome) OVER (PARTITION BY JobRole ORDER BY MonthlyIncome) AS income_gap
FROM hr_data
ORDER BY JobRole, MonthlyIncome;

-- 2.4 Income percentile rank company wide
SELECT
    EmployeeNumber,
    JobRole,
    MonthlyIncome,
    ROUND(PERCENT_RANK() OVER (ORDER BY MonthlyIncome) * 100, 2) AS income_percentile
FROM hr_data
ORDER BY income_percentile DESC;

-- ------------------------------------------------------------------------------------------------
-- COMMON TABLE EXPRESSION

-- 3.1 Attrition Risk Scoring using multi-step CTE
WITH satisfaction_flags AS (
    SELECT
        EmployeeNumber,
        Department,
        JobRole,
        MonthlyIncome,
        OverTime,
        JobSatisfaction,
        YearsSinceLastPromotion,
        WorkLifeBalance,
        CASE WHEN OverTime = 'Yes'              THEN 1 ELSE 0 END AS flag_overtime,
        CASE WHEN JobSatisfaction    <= 2        THEN 1 ELSE 0 END AS flag_low_satisfaction,
        CASE WHEN WorkLifeBalance    <= 2        THEN 1 ELSE 0 END AS flag_poor_wlb,
        CASE WHEN YearsSinceLastPromotion >= 3   THEN 1 ELSE 0 END AS flag_no_promotion
    FROM hr_data
),
risk_scored AS (
    SELECT
        *,
        flag_overtime + flag_low_satisfaction + flag_poor_wlb + flag_no_promotion AS risk_score
    FROM satisfaction_flags
)
SELECT
    EmployeeNumber,
    Department,
    JobRole,
    MonthlyIncome,
    risk_score,
    CASE
        WHEN risk_score >= 3 THEN 'High Risk'
        WHEN risk_score = 2  THEN 'Medium Risk'
        ELSE                      'Low Risk'
    END AS attrition_risk_category
FROM risk_scored
ORDER BY risk_score DESC;

-- 3.2 Department level summary using CTE
WITH dept_stats AS (
    SELECT
        Department,
        COUNT(*)                                                         AS total_emp,
        ROUND(AVG(MonthlyIncome), 0)                                     AS avg_income,
        ROUND(AVG(JobSatisfaction), 2)                                   AS avg_satisfaction,
        ROUND(AVG(YearsAtCompany), 1)                                    AS avg_tenure,
        SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)              AS attrition_count,
        ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
                    / COUNT(*), 2)                                       AS attrition_pct
    FROM hr_data
    GROUP BY Department
)
SELECT
    *,
    RANK() OVER (ORDER BY attrition_pct DESC) AS attrition_rank
FROM dept_stats;

-- ------------------------------------------------------------------------------------------------------
-- SUBQUERIES & CORRELATED SUBQUERIES 

-- 4.1 Employees earning above their department average income
SELECT
    EmployeeNumber,
    Department,
    JobRole,
    MonthlyIncome
FROM hr_data h
WHERE MonthlyIncome > (
    SELECT AVG(MonthlyIncome)
    FROM   hr_data
    WHERE  Department = h.Department
)
ORDER BY Department, MonthlyIncome DESC;

-- 4.2 Employees with highest income in their Job Role
SELECT
    EmployeeNumber,
    JobRole,
    MonthlyIncome
FROM hr_data
WHERE (JobRole, MonthlyIncome) IN (
    SELECT JobRole, MAX(MonthlyIncome)
    FROM   hr_data
    GROUP BY JobRole
);

-- ----------------------------------------------------------------------------------------------------------
 -- EMPLOYEE SEGMENTATION  (Business Insight Focus)
 
-- 5.1 Talent Matrix — segment by tenure and income
SELECT
    EmployeeNumber,
    JobRole,
    Department,
    YearsAtCompany,
    MonthlyIncome,
    CASE WHEN YearsAtCompany >= 5 THEN 'Veteran' ELSE 'Junior' END AS tenure_band,
    CASE WHEN MonthlyIncome >= 6000 THEN 'High Earner' ELSE 'Low Earner' END AS income_band,
    CASE
        WHEN YearsAtCompany >= 5 AND MonthlyIncome >= 6000 THEN 'Core Asset — Retain'
        WHEN YearsAtCompany >= 5 AND MonthlyIncome <  6000 THEN 'Underpaid Veteran — Review Pay'
        WHEN YearsAtCompany <  5 AND MonthlyIncome >= 6000 THEN 'High Cost New Hire — Monitor'
        ELSE                                                     'Entry Level — Develop'
    END AS talent_segment
FROM hr_data
ORDER BY talent_segment;

-- 5.2 Overtime impact on attrition and satisfaction
SELECT
    OverTime,
    COUNT(*)                                                         AS total,
    ROUND(AVG(JobSatisfaction), 2)                                   AS avg_job_satisfaction,
    ROUND(AVG(WorkLifeBalance), 2)                                   AS avg_wlb,
    ROUND(AVG(MonthlyIncome), 0)                                     AS avg_income,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)              AS attrition_count,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
                / COUNT(*), 2)                                       AS attrition_rate_pct
FROM hr_data
GROUP BY OverTime;

-- 5.3 Training effectiveness
SELECT
    TrainingTimesLastYear,
    COUNT(*)                                                         AS total_emp,
    ROUND(AVG(PerformanceRating), 2)                                 AS avg_performance,
    ROUND(AVG(PercentSalaryHike), 2)                                 AS avg_salary_hike_pct,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
                / COUNT(*), 2)                                       AS attrition_rate_pct
FROM hr_data
GROUP BY TrainingTimesLastYear
ORDER BY TrainingTimesLastYear;
-- -----------------------------------------------------------------------------------------------------------
 -- PROMOTION & CAREER GROWTH ANALYSIS

-- 6.1 Stagnant employees vs attrition
WITH stagnant AS (
    SELECT
        EmployeeNumber,
        Department,
        JobRole,
        JobLevel,
        YearsSinceLastPromotion,
        YearsAtCompany,
        Attrition,
        JobSatisfaction,
        CASE WHEN YearsSinceLastPromotion >= 4 
             THEN 'Stagnant' 
             ELSE 'Promoted Recently' 
        END AS promo_status
    FROM hr_data
)
SELECT
    promo_status,
    COUNT(*)                                                          AS total,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
                / COUNT(*), 2)                                        AS attrition_pct,
    ROUND(AVG(JobSatisfaction), 2)                                    AS avg_satisfaction
FROM stagnant
GROUP BY promo_status;

-- 6.2 Top 10% earners who still left the company
WITH income_ranked AS (
    SELECT
        EmployeeNumber,
        Department,
        JobRole,
        MonthlyIncome,
        Attrition,
        PERCENT_RANK() OVER (ORDER BY MonthlyIncome DESC) AS income_pct_rank
    FROM hr_data
)
SELECT
    EmployeeNumber,
    Department,
    JobRole,
    MonthlyIncome,
    ROUND(income_pct_rank * 100, 1) AS income_percentile
FROM income_ranked
WHERE income_pct_rank <= 0.10
  AND Attrition = 'Yes'
ORDER BY MonthlyIncome DESC;
-- -----------------------------------------------------------------------------------------------------
-- EXECUTIVE SUMMARY

-- 7.1 Complete company HR health summary
WITH base AS (
    SELECT
        Department,
        COUNT(*)                                                              AS headcount,
        ROUND(AVG(Age), 1)                                                    AS avg_age,
        ROUND(AVG(MonthlyIncome), 0)                                          AS avg_income,
        ROUND(AVG(JobSatisfaction), 2)                                        AS avg_satisfaction,
        ROUND(AVG(YearsAtCompany), 1)                                         AS avg_tenure_yrs,
        ROUND(AVG(YearsSinceLastPromotion), 1)                                AS avg_yrs_no_promo,
        SUM(CASE WHEN OverTime = 'Yes' THEN 1 ELSE 0 END)                     AS overtime_count,
        ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)
                    / COUNT(*), 2)                                            AS attrition_rate_pct
    FROM hr_data
    GROUP BY Department
)
SELECT
    *,
    RANK() OVER (ORDER BY attrition_rate_pct DESC)  AS attrition_rank,
    RANK() OVER (ORDER BY avg_satisfaction DESC)    AS satisfaction_rank,
    RANK() OVER (ORDER BY avg_income DESC)          AS income_rank
FROM base
ORDER BY attrition_rate_pct DESC;

-- ----------------------------------------------------------------------------------------------------------
-- STORED PROCEDURE
-- Create procedure to get any department's attrition
DELIMITER //
CREATE PROCEDURE GetDeptAttrition(IN dept_name VARCHAR(50))
BEGIN
    SELECT 
        Department, 
        COUNT(*) AS total_employees,
        SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS attrition_count,
        ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_pct,
        ROUND(AVG(MonthlyIncome), 0) AS avg_income,
        ROUND(AVG(JobSatisfaction), 2) AS avg_satisfaction
    FROM hr_data
    WHERE Department = dept_name
    GROUP BY Department;
END //
DELIMITER ;

-- Test it with all 3 departments
CALL GetDeptAttrition('Sales');
CALL GetDeptAttrition('Research & Development');
CALL GetDeptAttrition('Human Resources');

-- ---------------------------------------------------------------------------------------------------------------
-- VIEWS
-- View 1: High Risk Employees
CREATE OR REPLACE VIEW high_risk_employees AS
SELECT 
    EmployeeNumber, 
    Department, 
    JobRole, 
    MonthlyIncome,
    OverTime,
    JobSatisfaction,
    YearsSinceLastPromotion,
    WorkLifeBalance,
    CASE
        WHEN OverTime = 'Yes' AND JobSatisfaction <= 2 
             AND YearsSinceLastPromotion >= 3 THEN 'High Risk'
        WHEN OverTime = 'Yes' AND JobSatisfaction <= 2 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS attrition_risk
FROM hr_data;

-- View 2: Department Summary View
CREATE OR REPLACE VIEW dept_summary AS
SELECT 
    Department,
    COUNT(*) AS total_employees,
    ROUND(AVG(MonthlyIncome), 0) AS avg_income,
    ROUND(AVG(JobSatisfaction), 2) AS avg_satisfaction,
    ROUND(AVG(YearsAtCompany), 1) AS avg_tenure,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS attrition_count,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) 
                / COUNT(*), 2) AS attrition_pct
FROM hr_data
GROUP BY Department;

-- View 3: Salary Band Summary
CREATE OR REPLACE VIEW salary_band_summary AS
SELECT
    IncomeBand,
    Department,
    COUNT(*) AS total_employees,
    ROUND(AVG(MonthlyIncome), 0) AS avg_income,
    ROUND(AVG(JobSatisfaction), 2) AS avg_satisfaction,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS attrition_count
FROM hr_data
GROUP BY IncomeBand, Department
ORDER BY IncomeBand, Department;

-- Use all 3 views
SELECT * FROM high_risk_employees WHERE attrition_risk = 'High Risk';
SELECT * FROM dept_summary;
SELECT * FROM salary_band_summary;
