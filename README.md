# Credit Risk & Loan Default Analysis (Relational SQL & Google Colab)

An end-to-end banking and credit risk analytics project evaluating **28,638 clean borrower and loan records** using **SQLite** inside **Google Colab**. Rather than querying a single flat file, the dataset is normalized into three relational tables (`borrowers`, `loans`, and `credit_history`) linked by primary and foreign keys to demonstrate production-grade SQL querying—including multi-table `INNER JOIN`s, `CASE WHEN` risk bucketing, Common Table Expressions (`CTE`s), and Window Functions (`RANK()`, `NTILE(4)`, `SUM() OVER()`).

---

## Project Roadmap & Workflow

- [x] **1. Relational Database Normalization:** Cleaned 28,638 borrower records and normalized them into three relational SQLite tables (`borrowers`, `loans`, and `credit_history`) linked via `borrower_id` and `loan_id`.
- [x] **2. Executive Portfolio KPIs (`Query 1`):** Calculated total loan volume, principal disbursed, average interest rates, overall default rate, and total capital at risk using conditional aggregation (`SUM(CASE WHEN ...)`).
- [x] **3. Credit Grade Pricing & Risk Progression (`Query 2`):** Evaluated how default rates and interest pricing scale across credit grades **A** through **G**.
- [x] **4. Multi-Table Joins & Affordability Stress Testing (`Queries 3 & 4`):** Joined `loans` with `borrowers` and `credit_history` to measure default rates by home ownership (`RENT`, `MORTGAGE`, `OWN`) and Debt-to-Income (`loan_percent_income`) stress tiers cross-tabulated against prior bureau defaults.
- [x] **5. Advanced SQL Analytics (`Queries 5 & 6`):** Used `WITH` Common Table Expressions and Window Functions (`RANK()`, `SUM() OVER()`, `NTILE(4)`) to rank loan intents by credit loss share and segment borrowers into income quartiles.
- [x] **6. Visualization & Portfolio Export:** Exported standalone syntax-highlighted SQL scripts (`credit_risk_queries.sql`), visual risk charts, and complete documentation to GitHub.

---

## Key Credit Risk Insights

* **Credit Grade Risk Escalation:** Default rates climb sharply from single digits in top-tier **Grade A** loans to well over **60%–80%+** in high-risk **Grades F and G**, confirming strong grade separation while highlighting where high-grade losses require tighter underwriting caps.
* **Housing Status & Liquidity Buffer:** Multi-table `INNER JOIN` analysis reveals that **Renters (`RENT`)** experience significantly higher default rates than borrowers with a **Mortgage (`MORTGAGE`)** or outright home ownership (`OWN`), even on smaller average loan sizes.
* **Debt-to-Income (DTI) Cliff & Prior Defaults:** Borrowers whose loan-to-income ratio exceeds **30%–45% (`High` and `Critical Stress` tiers)**—especially those with a prior bureau default on file (`Y`)—exhibit a sharp jump in default probability.
* **Loan Purpose & Income Quartile Trends:** `DEBTCONSOLIDATION` and `MEDICAL` loans account for the largest shares of total defaulted capital, while `NTILE(4)` quartile segmentation shows default rates dropping steadily from the bottom 25%

* ---

## Visual Summary: Default Rates by Credit Grade & Loan Purpose

![Credit Risk Charts](credit_risk_charts.png)

---

## Repository Files & Tech Stack

* **Tools Used:** SQLite (`sqlite3`), Google Colab (Python, Pandas, Matplotlib), GitHub.
* `credit_risk_queries.sql` — Standalone, commented SQL script containing all 6 analytical queries (`JOIN`, `CASE WHEN`, `CTE`, `RANK`, `NTILE`).
* `SQL_Credit_Risk_Loan_Default_Analysis.ipynb` — Complete Google Colab notebook executing the relational database setup, SQL queries, and visual outputs.
* `credit_risk_charts.png` — High-resolution visual breakdown of default rates across credit grades (`A–G`) and loan purposes.

---

## Data Attribution
Dataset sourced from the public **Credit Risk Dataset** (`credit_risk_dataset.csv`, 32,581 raw records / 28,638 cleaned records across borrower demographics, loan terms, and credit bureau history), used for banking analytics and SQL portfolio demonstration.

income quartile (`Q1`) to the top 25% (`Q4`).

