# Global Superstore Sales & Profitability Analysis

From 2011 to 2014, sales grew **90.3%** and profit grew **102.5%**. Yet nearly one in four sales lines lost money. This analysis uses 51,290 line items to examine where discounts and product mix affected margins.

[Key findings](#key-insights) · [Power BI dashboard design](#power-bi-dashboard) · [Run the analysis](#how-to-run)

![Python](https://img.shields.io/badge/Python-Pandas-blue) ![SQL](https://img.shields.io/badge/SQL-MySQL-orange) ![Power BI](https://img.shields.io/badge/Power%20BI-DAX-yellow) ![Status](https://img.shields.io/badge/Status-Complete-brightgreen)

---

## Project Overview

This project analyzes Global Superstore's sales and profitability across 4 years, 147 countries, and 4,873 customers to answer a core question: **is the business's revenue growth actually profitable, and where exactly is money being lost?**

The project follows a full analytics pipeline: raw data inspection → cleaning → SQL star-schema modeling → Python EDA → Power BI dashboard design → evidence-based business insights → professional deliverables (report, presentation, documentation).

## Business Problem

Sales grew 90.3% from 2011 to 2014, but headline revenue growth can mask real profitability problems — over-discounting, chronically loss-making products, or underperforming categories hidden inside otherwise-positive totals. This project identifies exactly where that's happening using only the data itself, not assumptions.

## Objectives

- Clean and document a real-world, imperfect retail dataset
- Build a normalized, query-ready SQL data model (star schema)
- Answer 16 specific business questions using actual computed results
- Design a Power BI star-schema model with DAX measures and a 4-page dashboard
- Translate findings into evidence-based, actionable business recommendations

## Dataset

- **Source:** [Global Superstore dataset](https://www.kaggle.com/datasets/shekpaul/global-superstore) (Kaggle)
- **Size:** 51,290 rows × 27 columns (raw)
- **Period:** 2011-01-01 to 2014-12-31
- **Coverage:** 147 countries, 4,873 customers, 3,788 products, 3 categories, 17 sub-categories

## Tools & Technologies

| Category | Tools |
|---|---|
| Data Cleaning & EDA | Python (Pandas, Matplotlib, Seaborn), Jupyter Notebooks |
| Database | MySQL (star schema) |
| Business Intelligence | Power BI (data model + DAX) |
| Documentation | Excel, Markdown, Word, PDF, PowerPoint |

## Project Architecture

```
Raw CSV → Data Cleaning (Python) → Cleaned CSV/XLSX
   → MySQL Star Schema (fact_sales + 4 dimensions)
   → SQL Analysis (30+ queries) + Python EDA (15 charts)
   → Power BI Model + DAX Measures → 4-Page Dashboard
   → Business Insights → Report + Presentation + Documentation
```

See `09_Documentation/Project_Workflow.png` for the visual diagram.

## Data Cleaning

- Removed 2 non-analytical Tableau export artifacts (record-count column, week-number column)
- Converted date fields from text timestamps to proper Date type
- Standardized 457 Product IDs with inconsistent name spellings (4,392 affected rows)
- Verified zero invalid negative values across Sales, Quantity, Discount, Shipping Cost
- Full transformation log: [`02_Cleaned_Data/Data_Cleaning_Log.xlsx`](02_Cleaned_Data/Data_Cleaning_Log.xlsx)

## SQL Analysis

Normalized **star schema** (`global_superstore` database): `fact_sales` (line-item grain) + `dim_customer`, `dim_product`, `dim_location`, `dim_date`.

- `03_SQL/01_Create_Database.sql` → `06_Advanced_Analysis.sql`
- 30+ business queries covering Sales, Profit, Customers, Products, Shipping, Discount, and Time
- Techniques: `GROUP BY`, `HAVING`, `CASE`, `JOIN`, CTEs, subqueries, window/ranking functions (`RANK`, `DENSE_RANK`, `NTILE`, `LAG`)

## Data Model

Star schema mirrored identically between SQL and Power BI:

```
        dim_customer
             |
dim_date -- fact_sales -- dim_product
             |
        dim_location
```

Full design: [`04_PowerBI/01_Data_Model.md`](04_PowerBI/01_Data_Model.md)

## Power BI Dashboard

4-page executive dashboard design with DAX measures ([`04_PowerBI/02_DAX_Measures.txt`](04_PowerBI/02_DAX_Measures.txt)):

1. **Executive Overview** — KPIs, Sales/Profit trend, Category & Regional performance
2. **Sales & Product Analysis** — Sub-category sales, Top/Bottom 10 products, Discount analysis
3. **Customer & Regional Analysis** — Country/Region performance, Segments, Top customers
4. **Profitability & Recommendations** — Loss-making products, Discount vs Profit, Key findings

Full spec: [`04_PowerBI/03_Dashboard_Design.md`](04_PowerBI/03_Dashboard_Design.md)

## KPIs

| KPI | Value |
|---|---|
| Total Sales | $12,642,905 |
| Total Profit | $1,467,457 |
| Profit Margin | 11.6% |
| Total Orders | 25,035 |
| Total Customers | 4,873 |
| Sales Growth (2011→2014) | 90.3% |
| Loss-Making Line Items | 24.5% |

## Key Insights

- Profit grew faster than sales (102.5% vs 90.3%) — but **24.5% of all line items are still loss-making**
- Higher discounts were associated with lower profit (correlation of −0.32). Check margins by product before setting a discount cap.
- **Tables** is the only sub-category with net negative profit (-$64,083)
- **184 products** have high sales but negative profit — a hidden margin risk
- Top 20% of customers drive **50.5%** of total revenue (Pareto analysis)
- Technology and Office Supplies convert sales to profit more efficiently than Furniture

Full detail: [`08_Insights/Business_Insights.md`](08_Insights/Business_Insights.md) · [`08_Insights/Business_Questions_Answers.md`](08_Insights/Business_Questions_Answers.md)

## Business Recommendations

1. Cap discretionary discounts near 15-20% except for approved clearance stock
2. Conduct a pricing/cost review specifically for the Tables sub-category
3. Add profit-awareness to every product-level report, not sales alone
4. Build a retention program for the top-quartile customer segment
5. Prioritize growth investment in Technology & Office Supplies over Furniture
6. Review Same Day shipping cost-to-serve and pricing

## Project Structure

```
Global_Superstore_Data_Analysis/
├── 01_Raw_Data/            # Original, unmodified dataset
├── 02_Cleaned_Data/        # Cleaned CSV/XLSX + cleaning log
├── 03_SQL/                 # Star schema + 30+ analysis queries
├── 04_PowerBI/             # Data model, DAX measures, dashboard design
├── 05_Python/              # 3 executed Jupyter notebooks + charts
├── 06_Reports/             # Full project report (DOCX + PDF)
├── 07_Presentation/        # 12-slide project presentation (PPTX)
├── 08_Insights/            # Business insights + question answers
├── 09_Documentation/       # Data dictionary, workflow diagram, notes
└── README.md
```

## How to Run

1. **Python:** `pip install pandas matplotlib seaborn` → open notebooks in `05_Python/` in order (01 → 02 → 03)
2. **SQL:** Import `02_Cleaned_Data/Global_Superstore_Cleaned.csv`, then run scripts in `03_SQL/` in numeric order against a MySQL instance
3. **Power BI:** Follow `04_PowerBI/01_Data_Model.md` to build the model, paste measures from `02_DAX_Measures.txt`, build pages per `03_Dashboard_Design.md`

## Screenshots

Charts generated during EDA are available in `05_Python/charts/` (15 PNG files) and embedded throughout the project report (`06_Reports/Global_Superstore_Project_Report.pdf`).

## Limitations

- No cost-of-goods, marketing spend, or return/refund data — profit reflects only the recorded Profit column
- No customer satisfaction/churn data to validate retention recommendations
- "Opportunity/risk" observations are data-driven reads, not statistically validated forecasts

## Future Improvements

- Integrate cost and marketing-spend data for true unit-economics analysis
- Build a live Power BI dataset connection instead of static import
- Add customer churn/retention modeling using order recency and frequency
- Automate the cleaning pipeline as a reusable Python ETL script

## Author

[Satish Morya](https://github.com/SatisMorya) · [LinkedIn](https://linkedin.com/in/satish-m-8ba531293)
