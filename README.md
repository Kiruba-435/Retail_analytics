# Retail Analytics: End-to-End Data Science, SQL & Power BI Project

An end-to-end retail analytics portfolio project covering **raw data anomaly detection & cleaning**, **exploratory data analysis (Sales, Product, Customer RFM, Inventory)**, **machine learning churn prediction**, **SQL star-schema warehouse & business analytics**, and an **interactive 3-page Power BI dashboard**.

---

## Key Business Metrics & Findings

| Area | Highlight |
| :--- | :--- |
| **Data Quality** | Detected & fixed `1,688` duplicate sales rows, `1,933` missing `customer_id`s, `40` invalid `quantity <= 0` rows, mixed date formats, and inconsistent casing in `channel` & `city` |
| **Sales Performance** | **₹513.75M** Revenue \| **₹178.57M** Profit (**34.76%** Margin) \| **76,280** Orders \| **₹6,735** AOV |
| **Channel Mix** | **70.0%** In-Store vs **30.0%** Online |
| **Discount Impact** | `0%` discount yields **39.38%** margin vs `20%` discount dropping margin to **24.29%** |
| **Product & Returns** | Top categories: *Women's Wear* (₹151.6M) & *Home & Living* (₹150.0M); **5.62%** return rate (`10,657` returns) |
| **Customer RFM** | `5,999` active customers (`96.2%` repeat buyers): `1,895` Champions, `1,324` Loyal, `1,052` Potential, `1,728` At Risk |
| **Inventory Health** | `1,425` (**17.0%**) store-SKU records below reorder level (`94` out of stock) |
| **Churn Prediction** | Leak-free 90-day future window (`23.72%` churn rate); **Random Forest ROC-AUC = `0.914`** \| **Logistic Regression ROC-AUC = `0.910`** |

---

## Project Structure

```text
retail_analytics_project/
├── data/
│   ├── raw/                          # Original raw CSV datasets (6 files)
│   └── cleaned/                      # Validated & cleaned CSV datasets
├── notebooks/
│   ├── 01_retail_end_to_end_analysis.ipynb   # Cleaning, EDA (Sales/Product/Customer/Inventory) & Churn ML
│   └── 02_powerbi_data_prep_and_guide.ipynb  # Power BI CSV prep, Power Query (M), DAX & Dashboard guide
├── sql/
│   ├── 01_schema_and_indexes.sql     # Star-schema DDL & performance indexes
│   ├── 02_data_quality_audit.sql     # Automated SQL integrity & business-rule checks
│   ├── 03_business_views.sql         # Reusable views (vw_sales_enriched, vw_customer_rfm_sql, vw_inventory_alerts)
│   └── 04_valuable_business_queries.sql  # 9 analytical queries (LAG, DENSE_RANK, RFM, Market Basket, Churn)
├── powerbi/
│   ├── Retail_Analytics.pbip         # Power BI Project file (3 interactive pages)
│   ├── Retail_Analytics.Report/      # PBIR report definition + custom ExecutiveRetailTheme
│   ├── Retail_Analytics.SemanticModel/ # Tabular model.bim with DAX measures & RLS
│   ├── Retail_Analytics_Dashboard.html # Standalone interactive HTML dashboard
│   └── data/                         # 10 star-schema CSVs powering Power BI
├── outputs/
│   └── customer_churn_scores.csv     # Customer churn probabilities & risk bands
├── retail_project.db                 # SQLite database built from the cleaned star schema
├── requirements.txt
├── .gitignore
└── LICENSE
```

---

## Tech Stack
- **Python**: `pandas`, `numpy`, `scikit-learn`, `matplotlib`, `seaborn`
- **SQL**: SQLite (`retail_project.db`) — CTEs, Window Functions (`LAG`, `DENSE_RANK`, `NTILE`, `SUM() OVER`), Views, Indexes
- **BI & Visualization**: Power BI Desktop (`.pbip` / PBIR), Power Query (M), DAX, Row-Level Security (RLS)

---

## How to Run

### 1. Python Notebooks
```bash
pip install -r requirements.txt
jupyter notebook notebooks/
```
Run `notebooks/01_retail_end_to_end_analysis.ipynb` first, then `notebooks/02_powerbi_data_prep_and_guide.ipynb`.

### 2. SQL Analytics
Open `retail_project.db` in DB Browser for SQLite, DBeaver, or VS Code SQLite extension and run scripts in `sql/` (`01` → `04`).

### 3. Power BI Dashboard
- Open `powerbi/Retail_Analytics.pbip` in **Power BI Desktop** (update the CSV folder path in Power Query if cloned to a different directory, or re-run `02_powerbi_data_prep_and_guide.ipynb`).
- Or open `powerbi/Retail_Analytics_Dashboard.html` directly in any browser.
