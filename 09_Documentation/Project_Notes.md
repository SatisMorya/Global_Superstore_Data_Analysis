# Project Notes — Global Superstore Sales & Profitability Analysis

## Tools Used
- **Python (Pandas, Matplotlib, Seaborn)** — data cleaning, EDA, advanced analysis
- **Jupyter Notebooks** — reproducible, documented analysis workflow
- **MySQL** — normalized analytical database (star schema)
- **Power BI Desktop** — data modeling, DAX measures, 4-page dashboard
- **Microsoft Word / PDF** — project report
- **PowerPoint** — stakeholder presentation
- **Excel** — data dictionary, cleaning log, cleaned dataset export

## Workflow / Data Pipeline
```
Raw Data (Kaggle CSV, 51,290 rows)
        |
Data Cleaning (Python/Pandas) --> Cleaned CSV/XLSX + Cleaning Log
        |
SQL Data Model (MySQL star schema: fact_sales + 4 dim tables)
        |
EDA & Advanced Analysis (Python notebooks: 15 charts, 16 business questions)
        |
Power BI Dashboard (star-schema import, DAX measures, 4-page report)
        |
Business Insights, Project Report, Presentation, Documentation
```
See `09_Documentation/Project_Workflow.png` for the visual version.

## Key Assumptions
- The dataset's `Profit` column is treated as the authoritative profit figure; no separate cost-of-goods data was available to independently verify it.
- `Row_ID` was treated as the grain of the fact table (one row = one product line item within an order) since it was the only column guaranteed unique per row.
- Where a `Product.ID` had multiple `Product.Name` spellings, the most frequently occurring name was treated as canonical (rather than the first or last occurrence) since frequency is the most defensible "typical" value without an external product master list.
- `Sales`, `Quantity`, and `Discount` outliers (identified via IQR) were treated as genuine high-value/bulk transactions rather than data errors, since none violated logical bounds (no negative values, no discount > 100%).

## Cleaning Decisions (Summary)
| Decision | Reasoning |
|---|---|
| Dropped `记录数` and `weeknum` columns | Tableau export artifacts with no analytical value |
| Converted date columns to proper Date type | Enables time-series analysis in SQL/Power BI |
| Standardized Product.Name per Product.ID | Ensures accurate product-level aggregation |
| Retained the 1 Sales=0 row and 38 duplicate Order+Product combos | Verified as legitimate records, not errors |
| Renamed columns (dots to underscores) | SQL and DAX cannot reference column names containing dots |

Full detail: `02_Cleaned_Data/Data_Cleaning_Log.xlsx`

## SQL Methodology
- Designed a **star schema** (not a single flat table) to mirror standard BI/data-warehouse practice: one `fact_sales` table at line-item grain, plus `dim_customer`, `dim_product`, `dim_location`, `dim_date`.
- Used a **staging table** to load the cleaned CSV, then populated dimensions first (to generate surrogate keys like `location_id`), then the fact table via joins back to staging.
- Analysis queries progress from basic aggregation (`GROUP BY`, `HAVING`) to advanced patterns: **CTEs**, **window/ranking functions** (`RANK`, `DENSE_RANK`, `NTILE`, `LAG`), **correlated subqueries**, and **running totals** — chosen because they map directly to real BI questions (top-N per group, period-over-period growth, cumulative revenue).

## Power BI Methodology
- Mirrored the SQL star schema exactly, so DAX logic and SQL logic can be cross-validated against each other.
- Built a proper `Dim_Date` table via `CALENDAR()` and marked it as the official date table — required for Power BI's time-intelligence functions (`SAMEPERIODLASTYEAR`, `TOTALYTD`) to work correctly.
- Preferred **measures over calculated columns** throughout — measures recalculate dynamically with filter context (slicers, drill-through), while calculated columns are static and bloat the model.

## Important DAX Measures
| Measure | Purpose |
|---|---|
| `Total Sales` / `Total Profit` | Core aggregations |
| `Profit Margin %` | `DIVIDE([Total Profit],[Total Sales])` — safe division |
| `Sales Growth %` / `Profit Growth %` | Uses `SAMEPERIODLASTYEAR` for true YoY comparison |
| `Top Product` / `Top Customer` | Dynamic `TOPN` inside `CALCULATE` — updates with any slicer/filter |
| `% Loss Making Line Items` | Surfaces the 24.5% hidden-loss finding directly on the dashboard |

Full list: `04_PowerBI/02_DAX_Measures.txt`

## Reproducing This Project
1. Place the raw CSV in `01_Raw_Data/`
2. Run `05_Python/01_Data_Cleaning.ipynb` to produce the cleaned dataset
3. Run `05_Python/02_EDA.ipynb` and `03_Analysis.ipynb` for charts and deeper analysis
4. Execute the SQL scripts in `03_SQL/` in numeric order (01 through 06) against a MySQL instance
5. Import the cleaned data into Power BI Desktop following `04_PowerBI/01_Data_Model.md`, paste in the measures from `02_DAX_Measures.txt`, and build the pages per `03_Dashboard_Design.md`
