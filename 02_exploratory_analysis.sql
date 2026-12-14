-- ============================================================================
-- 02_exploratory_analysis.sql
-- Telco Customer Churn Analytics | Deep-Dive SQL Queries (MySQL 8.0+)
-- Covers: Aggregations, CTEs, Window Functions, Cohort Analysis, Revenue at Risk
-- ============================================================================

USE telco_churn_db;
SELECT COUNT(*) FROM telco_customers_clean;
-- Q1. Executive KPIs & Monthly Recurring Revenue (MRR) at Risk
SELECT
    COUNT(*)                                                                AS total_customers,
    SUM(churn_flag)                                                         AS churned_customers,
    ROUND(100.0 * AVG(churn_flag), 2)                                       AS churn_rate_pct,
    ROUND(SUM(monthly_charges), 2)                                          AS total_mrr_usd,
    ROUND(SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END), 2) AS lost_mrr_usd,
    ROUND(100.0 * SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END)
          / SUM(monthly_charges), 2)                                        AS pct_mrr_lost
FROM vw_customer_enriched;


-- Q2. Churn Rate & MRR Loss by Contract Type (with Share of Total Churn)
WITH contract_stats AS (
    SELECT
        contract_type,
        COUNT(*)                                                            AS customers,
        SUM(churn_flag)                                                     AS churned,
        ROUND(100.0 * AVG(churn_flag), 2)                                   AS churn_rate_pct,
        ROUND(SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END), 2) AS lost_mrr
    FROM vw_customer_enriched
    GROUP BY contract_type
)
SELECT
    contract_type,
    customers,
    churned,
    churn_rate_pct,
    lost_mrr,
    ROUND(100.0 * churned / SUM(churned) OVER (), 2)                        AS share_of_total_churn_pct,
    RANK() OVER (ORDER BY churn_rate_pct DESC)                              AS risk_rank
FROM contract_stats
ORDER BY risk_rank;


-- Q3. Tenure Cohort Analysis with Cumulative Churn & Retention Curve
WITH cohort_agg AS (
    SELECT
        tenure_cohort,
        COUNT(*)                                                            AS cohort_size,
        SUM(churn_flag)                                                     AS churned_count,
        ROUND(100.0 * AVG(churn_flag), 2)                                   AS cohort_churn_pct,
        ROUND(AVG(monthly_charges), 2)                                      AS avg_monthly_charge
    FROM vw_customer_enriched
    GROUP BY tenure_cohort
)
SELECT
    tenure_cohort,
    cohort_size,
    churned_count,
    cohort_churn_pct,
    avg_monthly_charge,
    SUM(churned_count) OVER (ORDER BY tenure_cohort)                        AS cumulative_churned,
    ROUND(100.0 * SUM(churned_count) OVER (ORDER BY tenure_cohort)
          / SUM(churned_count) OVER (), 2)                                  AS cumulative_churn_share_pct
FROM cohort_agg
ORDER BY tenure_cohort;


-- Q4. Payment Method & Paperless Billing Interaction
SELECT
    payment_method,
    paperless_billing,
    COUNT(*)                                                                AS customers,
    SUM(churn_flag)                                                         AS churned,
    ROUND(100.0 * AVG(churn_flag), 2)                                       AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2)                                          AS avg_mrr
FROM vw_customer_enriched
GROUP BY payment_method, paperless_billing
HAVING COUNT(*) >= 1   -- Increase to >= 100 when running on full 7,043-row CSV
ORDER BY churn_rate_pct DESC;


-- Q5. Impact of Value-Added Services (TechSupport & OnlineSecurity) on Fiber Optic Churn
SELECT
    internet_service,
    online_security,
    tech_support,
    COUNT(*)                                                                AS customers,
    ROUND(100.0 * AVG(churn_flag), 2)                                       AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2)                                          AS avg_monthly_charge
FROM vw_customer_enriched
WHERE internet_service != 'No'
GROUP BY internet_service, online_security, tech_support
ORDER BY internet_service, churn_rate_pct DESC;


-- Q6. Top 15 High-Value Retained Customers at Elevated Risk Profile
-- (Month-to-month, Fiber optic, Electronic check, Tenure <= 12m, ranked by MonthlyCharges)
WITH at_risk_pool AS (
    SELECT
        customer_id,
        tenure_months,
        contract_type,
        internet_service,
        payment_method,
        monthly_charges,
        total_charges,
        active_addon_count,
        DENSE_RANK() OVER (ORDER BY monthly_charges DESC) AS charge_rank
    FROM vw_customer_enriched
    WHERE churn_flag = 0
      AND contract_type = 'Month-to-month'
      AND internet_service = 'Fiber optic'
      AND tenure_months <= 12
)
SELECT *
FROM at_risk_pool
WHERE charge_rank <= 15
ORDER BY monthly_charges DESC;


-- Q7. Add-on Service Stickiness: Does Bundling Reduce Churn?
SELECT
    active_addon_count,
    COUNT(*)                                                                AS customers,
    SUM(churn_flag)                                                         AS churned,
    ROUND(100.0 * AVG(churn_flag), 2)                                       AS churn_rate_pct,
    ROUND(AVG(tenure_months), 1)                                            AS avg_tenure_months,
    ROUND(AVG(monthly_charges), 2)                                          AS avg_mrr
FROM vw_customer_enriched
GROUP BY active_addon_count
ORDER BY active_addon_count;
