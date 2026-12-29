# Telecom Customer Churn & AI-Targeted Retention ROI Simulator

An end-to-end **SQL → Python (XGBoost + SHAP) → Power BI** analytics project that diagnoses **$137,086.65/month in lost recurring revenue (~$1.65M annualized)**, isolates the active subscribers most likely to leave, and lets leadership stress-test retention campaign ROI before spending budget.

## Executive Summary
* **Business Problem:** Historical churn reached **26.54%** (1,869 of 7,043 accounts), led by **Month-to-Month contracts** (45.84% churn, $118.8K/mo lost MRR — 86.7% of all lost MRR) and **Competitor offers** ($64K lost MRR).
* **AI Solution:** An **XGBoost classifier (0.930 Test ROC-AUC)** scored all **4,720 established active (`Stayed`) accounts**—excluding 454 newly onboarded (`Joined`) accounts and post-churn leakage fields (`churn_category`, `churn_reason`)—and flagged **49 High-Risk accounts** (>70% probability) representing **$4,312.10/month ($51,745.20/year)** at risk.
* **Projected Pilot Impact:** Targeting those 49 accounts with a **$50 retention offer** (**$2,450 budget**) at an assumed **30% Expected Save Rate** (~15 accounts) is projected to preserve **$15,523.56 gross**, yielding **$13,073.56 in net annual saved revenue (~5.3× net ROI)**, with break-even around **3 average accounts (~6% save rate)**.

📄 **[Read the 1-Page Executive Strategy Memo](docs/PERSONAL%20PROJECT%20CUSTOMER%20TELECOM%20CHURN%20PREDICTION.pdf)**

---

## Repository Structure
- `docs/` — 1-page Executive Strategy Memo PDF
- `images/` — Power BI dashboard, Star Schema Model View, and SHAP screenshots
- `notebooks/` — Google Colab XGBoost + SHAP modeling notebook (`.ipynb`)
- `postgresql/` — Staging, audit, baseline KPI, and Star Schema SQL scripts
- `power_bi/` — Power BI Desktop report (`.pbix`) with What-If ROI Simulator
- `raw_data/` — Original telecom CSVs and data dictionary (source: Maven Analytics Telecom Customer Churn / Kaggle mirror)
- `processed_data/` — Cleaned staging table export and `customer_risk_scores.csv`
- `star_schema_csv_files/` — Exported fact and dimension CSV tables loaded into Power BI

---

## Architecture & Tech Stack

| Layer | Tooling | Key Deliverable |
| :--- | :--- | :--- |
| **Data Engineering & Analytics** | PostgreSQL (`pgAdmin 4`) | Null/quality audit, baseline KPI queries, 4-table Star Schema (`fact_customer_churn`, `dim_customer`, `dim_service_contract`, `dim_location`) |
| **Predictive Modeling & XAI** | Python (`pandas`, `scikit-learn`, `XGBoost`, `SHAP` in Colab) | Leakage-free 80/20 stratified pipeline, model comparison, SHAP attribution, `customer_risk_scores.csv` |
| **BI & Decision Support** | Power BI Desktop (DAX, What-If Parameters) | Star Schema Model View, 3-page dashboard, dynamic button-slicer ROI Simulator, ranked action list |

---

## Key Analytical Findings
* **Contract Lock-In Drives Churn:** Month-to-Month subscribers churn at **45.84%** vs. **10.71%** (One-Year) and **2.55%** (Two-Year)—and account for **42 of the 49** High-Risk active accounts.
* **Fiber Optic & High Monthly Bills:** Fiber Optic plans churn at **40.72%** vs. **25.66%** (Cable) and **18.58%** (DSL).
* **Competitor Poaching Dominates Revenue Loss:** Competitor offers drive **$64K** in lost MRR, ahead of Dissatisfaction ($23K), Service Attitude ($22K), Price ($15K), and Other ($14K).
* **SHAP Explainability:** Low tenure, high monthly charges, older age, and Fiber Optic service push churn risk upward; referrals, dependents, and 1–2 year contracts act as strong retention shields.

---

## Model Performance (Stratified 80/20 Holdout — 1,318 Test Accounts)

| Model | Test ROC-AUC | Precision (Churn = 1) | Recall (Churn = 1) |
| :--- | :---: | :---: | :---: |
| Logistic Regression (Baseline) | 0.911 | 0.72 | 0.70 |
| Random Forest (Default) | 0.918 | 0.83 | 0.63 |
| Random Forest (Tuned) | 0.919 | 0.84 | 0.62 |
| **XGBoost (Selected)** | **0.930** | **0.83** | **0.68** |

**Active Cohort Risk Tiers (`4,720 Stayed Accounts`):**
* **High Risk (`> 0.70`):** 49 accounts — *Monday Morning Call List* (42 Month-to-Month, 7 One-Year)
* **Medium Risk (`0.40 – 0.70`):** 229 accounts — *Automated outreach / A/B test expansion*
* **Low Risk (`≤ 0.40`):** 4,442 accounts — *No discount needed*

---

## Dashboard & Visual Walkthrough

### 1. Executive Overview & Live What-If ROI Simulator
![Executive Overview](images/Final%20Baseline%20KPIS.png)

### 2. Why Customers Leave (SQL + Predictive Concentration)
![Why Customers Leave](images/Why_Customers_leave.png)

### 3. Monday Morning Action List
![Monday Morning Action List](images/Ranked_table_per_churn_probability.png)

### Star Schema Data Model & SHAP Feature Attribution
![Power BI Star Schema](images/Final_star_schema.png)
![SHAP Summary Plot](images/Shap%20graph%20form%20python.png)

---

## Limitations & Next Steps
* **Precision–Recall Trade-Off:** At a 0.50 cutoff, 0.83 Precision curbs wasted offers on false alarms, while 0.68 Recall leaves ~32% of actual churners unflagged (False Negatives). Restricting Phase 1 to the >70% tier prioritizes efficiency while leaving 229 Medium-Risk accounts uncontacted.
* **Data Scope:** Relies on a static snapshot without live support/outage logs, assumes 12-month post-save retention, and scores *churn propensity* rather than offer *uplift*.
* **Validation Plan:** Run a 60-day **80/20 A/B holdout test** across High- and Medium-Risk tiers (278 accounts) to measure incremental retention lift before scaling budget.

---

## License
This project is released under the [MIT License](LICENSE). Original dataset credit goes to Maven Analytics (*Telecom Customer Churn*).
