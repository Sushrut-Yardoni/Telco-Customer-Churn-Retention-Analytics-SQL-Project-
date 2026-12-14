# SQL Based Project: Telco Customer Churn & Retention Analytics

## 1. Project Overview
A pure **MySQL 8.0+ Data Analytics project** analyzing **Telco Customer Churn** to diagnose churn drivers, quantify Monthly Recurring Revenue (MRR) at risk, rank contract risk, track tenure cohort retention, and identify high-value at-risk customers.

## 2. Folder Structure
- `01_database_setup_and_load.sql` — Full database creation (`CREATE DATABASE IF NOT EXISTS telco_churn_db;`, `USE telco_churn_db;`), `CREATE TABLE` schemas (`telco_customers_raw`, `telco_customers_clean` with `PRIMARY KEY` and `CHECK` constraints), 30 manual `INSERT INTO` customer records, indexes, and analytical views (`vw_customer_enriched`, `vw_churn_summary`).
- `02_exploratory_analysis.sql` — 7 analytical SQL queries covering:
  - **Q1**: Executive KPIs & MRR at Risk
  - **Q2**: Churn Rate & MRR Loss by Contract Type (`WITH` CTE + `RANK() OVER`)
  - **Q3**: Tenure Cohort Analysis with Cumulative Churn (`SUM() OVER`)
  - **Q4**: Payment Method & Paperless Billing Interaction (`HAVING`)
  - **Q5**: Value-Added Services (`TechSupport` & `OnlineSecurity`) Impact
  - **Q6**: Top 15 High-Value Retained Customers at Elevated Risk (`DENSE_RANK() OVER`)
  - **Q7**: Add-on Service Stickiness (0–7 Add-ons)

## 3. How to Run (MySQL Workbench 8.0+)
1. Open `01_database_setup_and_load.sql` in **MySQL Workbench** and press `Ctrl + Shift + Enter` (Execute All) to create `telco_churn_db`, load the 30 customer records, clean `TotalCharges`, and build indexes and views.
2. Open `02_exploratory_analysis.sql` and press `Ctrl + Shift + Enter` to view the Result Grid outputs for queries **Q1–Q7**.
