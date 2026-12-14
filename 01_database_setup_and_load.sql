-- ============================================================================
-- 01_database_setup_and_load.sql
-- Full Database Creation, Table Schemas, Data Loading & Analytical Views
-- ============================================================================

-- 1. Database Creation (MySQL / MariaDB / SQL Server)
CREATE DATABASE IF NOT EXISTS telco_churn_db;
USE telco_churn_db;

-- 2. Drop existing objects for clean re-runs
DROP VIEW IF EXISTS vw_churn_summary;
DROP VIEW IF EXISTS vw_customer_enriched;
DROP TABLE IF EXISTS telco_customers_clean;
DROP TABLE IF EXISTS telco_customers_raw;

-- 3. Raw Staging Table Schema (matches data/telco_churn.csv)
CREATE TABLE telco_customers_raw (
    customerID          VARCHAR(20)     NOT NULL,
    gender              VARCHAR(10),
    SeniorCitizen       INTEGER,
    Partner             VARCHAR(5),
    Dependents          VARCHAR(5),
    tenure              INTEGER,
    PhoneService        VARCHAR(5),
    MultipleLines       VARCHAR(25),
    InternetService     VARCHAR(25),
    OnlineSecurity      VARCHAR(25),
    OnlineBackup        VARCHAR(25),
    DeviceProtection    VARCHAR(25),
    TechSupport         VARCHAR(25),
    StreamingTV         VARCHAR(25),
    StreamingMovies     VARCHAR(25),
    Contract            VARCHAR(25),
    PaperlessBilling    VARCHAR(5),
    PaymentMethod       VARCHAR(40),
    MonthlyCharges      DECIMAL(10, 2),
    TotalCharges        VARCHAR(20),
    Churn               VARCHAR(5),
    PRIMARY KEY (customerID)
);

-- 3b. Manual Data Entry via SQL INSERT Statements (30 Customer Records)
INSERT INTO telco_customers_raw VALUES
('7590-VHVEG', 'Female', 0, 'Yes', 'No', 1, 'No', 'No phone service', 'DSL', 'No', 'Yes', 'No', 'No', 'No', 'No', 'Month-to-month', 'Yes', 'Electronic check', 29.85, '29.85', 'No'),
('5575-GNVDE', 'Male', 0, 'No', 'No', 34, 'Yes', 'No', 'DSL', 'Yes', 'No', 'Yes', 'No', 'No', 'No', 'One year', 'No', 'Mailed check', 56.95, '1889.5', 'No'),
('3668-QPYBK', 'Male', 0, 'No', 'No', 2, 'Yes', 'No', 'DSL', 'Yes', 'Yes', 'No', 'No', 'No', 'No', 'Month-to-month', 'Yes', 'Mailed check', 53.85, '108.15', 'Yes'),
('7795-CFOCW', 'Male', 0, 'No', 'No', 45, 'No', 'No phone service', 'DSL', 'Yes', 'No', 'Yes', 'Yes', 'No', 'No', 'One year', 'No', 'Bank transfer (automatic)', 42.30, '1840.75', 'No'),
('9237-HQITU', 'Female', 0, 'No', 'No', 2, 'Yes', 'No', 'Fiber optic', 'No', 'No', 'No', 'No', 'No', 'No', 'Month-to-month', 'Yes', 'Electronic check', 70.70, '151.65', 'Yes'),
('9305-CDSKC', 'Female', 0, 'No', 'No', 8, 'Yes', 'Yes', 'Fiber optic', 'No', 'No', 'Yes', 'No', 'Yes', 'Yes', 'Month-to-month', 'Yes', 'Electronic check', 99.65, '820.5', 'Yes'),
('1452-KIOVK', 'Male', 0, 'No', 'Yes', 22, 'Yes', 'Yes', 'Fiber optic', 'No', 'Yes', 'No', 'No', 'Yes', 'No', 'Month-to-month', 'Yes', 'Credit card (automatic)', 89.10, '1949.4', 'No'),
('6713-OKOMC', 'Female', 0, 'No', 'No', 10, 'No', 'No phone service', 'DSL', 'Yes', 'No', 'No', 'No', 'No', 'No', 'Month-to-month', 'No', 'Mailed check', 29.75, '301.9', 'No'),
('7892-POOKP', 'Female', 0, 'Yes', 'No', 28, 'Yes', 'Yes', 'Fiber optic', 'No', 'No', 'Yes', 'Yes', 'Yes', 'Yes', 'Month-to-month', 'Yes', 'Electronic check', 104.80, '3046.05', 'Yes'),
('6388-TABGU', 'Male', 0, 'No', 'Yes', 62, 'Yes', 'No', 'DSL', 'Yes', 'Yes', 'No', 'No', 'No', 'No', 'One year', 'No', 'Bank transfer (automatic)', 56.15, '3487.95', 'No'),
('9763-GRSKD', 'Male', 0, 'Yes', 'Yes', 13, 'Yes', 'No', 'DSL', 'Yes', 'No', 'No', 'No', 'No', 'No', 'Month-to-month', 'Yes', 'Mailed check', 49.95, '587.45', 'No'),
('7469-LKBCI', 'Male', 0, 'No', 'No', 16, 'Yes', 'No', 'No', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'Two year', 'No', 'Credit card (automatic)', 18.95, '326.8', 'No'),
('8091-TTVAX', 'Male', 0, 'Yes', 'No', 58, 'Yes', 'Yes', 'Fiber optic', 'No', 'No', 'Yes', 'No', 'Yes', 'Yes', 'One year', 'No', 'Credit card (automatic)', 100.35, '5681.1', 'No'),
('0280-XJGEX', 'Male', 0, 'No', 'No', 49, 'Yes', 'Yes', 'Fiber optic', 'No', 'Yes', 'Yes', 'No', 'Yes', 'Yes', 'Month-to-month', 'Yes', 'Bank transfer (automatic)', 103.70, '5036.3', 'Yes'),
('4472-LVYGI', 'Female', 0, 'Yes', 'Yes', 0, 'No', 'No phone service', 'DSL', 'Yes', 'No', 'Yes', 'Yes', 'Yes', 'No', 'Two year', 'Yes', 'Bank transfer (automatic)', 52.55, '', 'No'),
('5129-JLPIS', 'Male', 0, 'No', 'No', 6, 'Yes', 'Yes', 'Fiber optic', 'No', 'No', 'Yes', 'No', 'Yes', 'Yes', 'Month-to-month', 'Yes', 'Electronic check', 102.50, '615.0', 'No'),
('3655-SNQYZ', 'Female', 1, 'Yes', 'No', 69, 'Yes', 'Yes', 'Fiber optic', 'Yes', 'Yes', 'Yes', 'Yes', 'Yes', 'Yes', 'Two year', 'No', 'Credit card (automatic)', 113.25, '7895.15', 'No'),
('8191-XWSZG', 'Female', 0, 'No', 'No', 52, 'Yes', 'No', 'No', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'One year', 'No', 'Mailed check', 20.65, '1022.95', 'No'),
('9959-WOFKT', 'Male', 0, 'No', 'Yes', 71, 'Yes', 'Yes', 'Fiber optic', 'Yes', 'No', 'Yes', 'No', 'Yes', 'Yes', 'Two year', 'No', 'Bank transfer (automatic)', 106.70, '7382.25', 'No'),
('4190-MFLUW', 'Female', 0, 'Yes', 'Yes', 10, 'Yes', 'No', 'DSL', 'No', 'No', 'Yes', 'Yes', 'No', 'No', 'Month-to-month', 'No', 'Credit card (automatic)', 55.20, '528.35', 'Yes'),
('4183-MYFRB', 'Female', 1, 'No', 'No', 21, 'Yes', 'No', 'Fiber optic', 'No', 'Yes', 'Yes', 'No', 'No', 'Yes', 'Month-to-month', 'Yes', 'Electronic check', 90.05, '1862.9', 'No'),
('1680-VDCWW', 'Male', 0, 'Yes', 'No', 12, 'Yes', 'No', 'No', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'One year', 'No', 'Bank transfer (automatic)', 19.80, '202.25', 'No'),
('1066-JKSGK', 'Male', 0, 'No', 'No', 1, 'Yes', 'No', 'No', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'No internet service', 'Month-to-month', 'No', 'Mailed check', 20.15, '20.15', 'Yes'),
('3638-WEABW', 'Female', 0, 'Yes', 'No', 58, 'Yes', 'Yes', 'DSL', 'No', 'Yes', 'No', 'Yes', 'No', 'No', 'Two year', 'Yes', 'Credit card (automatic)', 59.90, '3505.1', 'No'),
('6322-HRPFA', 'Male', 0, 'Yes', 'Yes', 49, 'Yes', 'No', 'DSL', 'Yes', 'Yes', 'No', 'Yes', 'No', 'No', 'Month-to-month', 'No', 'Credit card (automatic)', 59.60, '2970.3', 'No'),
('6865-JZNKO', 'Female', 0, 'No', 'No', 30, 'Yes', 'No', 'DSL', 'Yes', 'Yes', 'No', 'No', 'No', 'No', 'Month-to-month', 'Yes', 'Bank transfer (automatic)', 55.30, '1530.6', 'No'),
('6467-CHFZW', 'Male', 0, 'Yes', 'Yes', 47, 'Yes', 'Yes', 'Fiber optic', 'No', 'Yes', 'No', 'No', 'Yes', 'Yes', 'Month-to-month', 'Yes', 'Electronic check', 99.35, '4749.15', 'Yes'),
('8665-UTDHZ', 'Male', 0, 'Yes', 'Yes', 1, 'No', 'No phone service', 'DSL', 'No', 'Yes', 'No', 'No', 'No', 'No', 'Month-to-month', 'No', 'Electronic check', 30.20, '30.2', 'Yes'),
('5248-YGIJN', 'Male', 0, 'Yes', 'No', 72, 'Yes', 'Yes', 'DSL', 'Yes', 'Yes', 'Yes', 'Yes', 'Yes', 'Yes', 'Two year', 'Yes', 'Credit card (automatic)', 90.25, '6369.45', 'No'),
('8773-HHUOZ', 'Female', 0, 'No', 'Yes', 17, 'Yes', 'No', 'DSL', 'No', 'No', 'No', 'No', 'Yes', 'Yes', 'Month-to-month', 'Yes', 'Mailed check', 64.70, '1093.1', 'Yes');

-- 4. Cleaned Analytical Table with Primary Key & Check Constraints
CREATE TABLE telco_customers_clean (
    customer_id         VARCHAR(20)     PRIMARY KEY,
    gender              VARCHAR(10)     NOT NULL,
    senior_citizen      INTEGER         NOT NULL CHECK (senior_citizen IN (0, 1)),
    has_partner         VARCHAR(5)      NOT NULL,
    has_dependents      VARCHAR(5)      NOT NULL,
    tenure_months       INTEGER         NOT NULL CHECK (tenure_months >= 0),
    phone_service       VARCHAR(5)      NOT NULL,
    multiple_lines      VARCHAR(25)     NOT NULL,
    internet_service    VARCHAR(25)     NOT NULL,
    online_security     VARCHAR(25)     NOT NULL,
    online_backup       VARCHAR(25)     NOT NULL,
    device_protection   VARCHAR(25)     NOT NULL,
    tech_support        VARCHAR(25)     NOT NULL,
    streaming_tv        VARCHAR(25)     NOT NULL,
    streaming_movies    VARCHAR(25)     NOT NULL,
    contract_type       VARCHAR(25)     NOT NULL,
    paperless_billing   VARCHAR(5)      NOT NULL,
    payment_method      VARCHAR(40)     NOT NULL,
    monthly_charges     DECIMAL(10, 2)  NOT NULL CHECK (monthly_charges >= 0),
    total_charges       DECIMAL(12, 2)  NOT NULL CHECK (total_charges >= 0),
    churn_label         VARCHAR(5)      NOT NULL,
    churn_flag          INTEGER         NOT NULL CHECK (churn_flag IN (0, 1))
);

-- 5. Clean & Insert Data from Staging into Analytical Table
INSERT INTO telco_customers_clean
SELECT
    customerID                                              AS customer_id,
    gender,
    SeniorCitizen                                           AS senior_citizen,
    Partner                                                 AS has_partner,
    Dependents                                              AS has_dependents,
    CAST(tenure AS SIGNED)                                  AS tenure_months,
    PhoneService                                            AS phone_service,
    MultipleLines                                           AS multiple_lines,
    InternetService                                         AS internet_service,
    OnlineSecurity                                          AS online_security,
    OnlineBackup                                            AS online_backup,
    DeviceProtection                                        AS device_protection,
    TechSupport                                             AS tech_support,
    StreamingTV                                             AS streaming_tv,
    StreamingMovies                                         AS streaming_movies,
    Contract                                                AS contract_type,
    PaperlessBilling                                        AS paperless_billing,
    PaymentMethod                                           AS payment_method,
    CAST(MonthlyCharges AS DECIMAL(10, 2))                  AS monthly_charges,
    CASE
        WHEN TRIM(TotalCharges) = '' OR TotalCharges IS NULL THEN 0.00
        ELSE CAST(TotalCharges AS DECIMAL(12, 2))
    END                                                     AS total_charges,
    Churn                                                   AS churn_label,
    CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END               AS churn_flag
FROM telco_customers_raw;

-- 6. Indexes for Query Performance
CREATE INDEX idx_clean_contract ON telco_customers_clean (contract_type);
CREATE INDEX idx_clean_internet ON telco_customers_clean (internet_service);
CREATE INDEX idx_clean_churn    ON telco_customers_clean (churn_flag);

-- 7. Enriched Customer View (Tenure Cohorts, Charge Tiers, Active Add-on Count)
CREATE VIEW vw_customer_enriched AS
SELECT
    *,
    CASE
        WHEN tenure_months = 0          THEN '00_New (0m)'
        WHEN tenure_months <= 12        THEN '01_0-1 Year'
        WHEN tenure_months <= 24        THEN '02_1-2 Years'
        WHEN tenure_months <= 48        THEN '03_2-4 Years'
        ELSE '04_4+ Years'
    END AS tenure_cohort,
    CASE
        WHEN monthly_charges < 35       THEN 'Low (<$35)'
        WHEN monthly_charges < 70       THEN 'Medium ($35-$70)'
        WHEN monthly_charges < 95       THEN 'High ($70-$95)'
        ELSE 'Premium ($95+)'
    END AS charge_tier,
    (
        (CASE WHEN phone_service = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN online_security = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN online_backup = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN device_protection = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN tech_support = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN streaming_tv = 'Yes' THEN 1 ELSE 0 END) +
        (CASE WHEN streaming_movies = 'Yes' THEN 1 ELSE 0 END)
    ) AS active_addon_count
FROM telco_customers_clean;

-- 8. Executive Churn Summary View
CREATE VIEW vw_churn_summary AS
SELECT
    contract_type,
    internet_service,
    COUNT(*)                                AS total_customers,
    SUM(churn_flag)                         AS churned_customers,
    ROUND(100.0 * AVG(churn_flag), 2)       AS churn_rate_pct,
    ROUND(SUM(monthly_charges), 2)          AS total_mrr,
    ROUND(SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END), 2) AS churned_mrr
FROM vw_customer_enriched
GROUP BY contract_type, internet_service;
