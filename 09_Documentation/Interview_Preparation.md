# Interview Preparation — Global Superstore Sales & Profitability Analysis

All answers are grounded in the actual work done on this project — real numbers, real design decisions, no invented details.

---

## Narrative / Storytelling Questions

**"Tell me about your project."**
> I analyzed the Global Superstore dataset — about 51,000 retail transactions across 4 years and 147 countries. I took it through a full pipeline: inspected and cleaned the raw data, built a normalized MySQL star-schema database, wrote 30+ SQL queries, did exploratory analysis in Python, designed a Power BI dashboard with DAX measures, and turned everything into a business insights report. The headline finding was that while sales grew 90% over the period, about a quarter of all transactions were actually losing money — mostly driven by heavy discounting and a specific underperforming sub-category (Tables).

**"Why did you choose this project?"**
> I wanted a project that covered the full analytics stack a Data Analyst role actually needs — not just charts, but data cleaning, SQL modeling, and BI dashboard design together. The Global Superstore dataset is realistic: it has actual messiness (inconsistent product naming, mixed data types, a foreign-language artifact column) rather than being pre-cleaned, so the cleaning phase was genuine work, not a formality.

**"What was your biggest challenge?"**
> Two things. First, 457 Product IDs had 2-3 different spelling variants for the same product name, which would have broken any product-level aggregation if I hadn't standardized them — I resolved it by mapping each ID to its most frequently occurring name. Second, deciding what counted as a genuine data issue versus a legitimate business scenario — for example, 38 rows shared the same Order ID and Product ID; I had to verify these were real repeat line items in an order, not duplicate records, before deciding not to remove them.

**"How did you clean the data?"**
> I started by fully inspecting the raw data — missing values (zero), duplicates (zero), data types, and value ranges — before changing anything. Then I dropped two non-analytical columns left over from the Tableau export, converted date fields from text to proper Date types, standardized product naming, and verified there were no invalid negative values in Sales, Quantity, or Shipping Cost. Every change is logged in a cleaning log with the column, issue, number of affected rows, action taken, and reasoning — so it's fully auditable.

**"Why did you use SQL?"**
> SQL is how this kind of data actually gets queried in production — I wanted to demonstrate I could design a proper relational model, not just work in a single flat file. I built a star schema instead of one big table because it's the standard analytical pattern: a fact table for transactions plus dimension tables for customers, products, location, and date. That let me write efficient, indexed queries and also gave me a model I could import into Power BI unchanged.

**"Why Power BI?"**
> Power BI is one of the most widely used BI tools in industry, and using the same star schema I'd already built in SQL let me show that the same data model works across both a query layer and a visualization layer — that consistency is exactly what you want in a real analytics stack. I designed measures with DAX rather than calculated columns wherever possible, since measures respond correctly to whatever filters or slicers a user applies on the dashboard.

**"What insights did you find?"**
> The most important one: overall profit margin looked healthy at 11.6%, but 24.5% of individual line items were actually losing money — that's hidden by the aggregate numbers. Digging further, I found discounts above roughly 20-30% reliably pushed transactions into negative profit, and one entire sub-category, Tables, was net-loss across the whole period. I also found the top 20% of customers generate about half of all revenue, which has retention implications.

**"What would you improve?"**
> I'd want to bring in cost-of-goods and marketing-spend data, which weren't in this dataset — right now "Profit" is taken as given, so I can't independently verify what's driving the losses beyond discount level. I'd also want customer churn data to actually test whether the retention recommendation I made is worth acting on, rather than just inferring it from revenue concentration.

---

## Project Explanation Questions (10)

1. **What is the grain of your fact table?** One row = one product line item within one order (same grain as the source `Row.ID`).
2. **Why star schema instead of one flat table?** Faster indexed joins, single place to fix dimension data (e.g. product naming), and a model that ports directly to Power BI.
3. **How many rows and columns in the raw data?** 51,290 rows, 27 columns.
4. **What was the biggest data quality issue?** 457 Product IDs mapped to 2-3 different Product Name spellings (4,392 affected rows).
5. **Did you find any missing values?** Zero — verified across all 27 columns before any cleaning.
6. **What time period does the data cover?** January 2011 to December 2014 (4 years).
7. **How did you validate your cleaned data matched your raw data?** Reconciled total Sales and Profit sums between the Python EDA output and the SQL `fact_sales` validation query — both matched (~$12.64M sales, ~$1.47M profit).
8. **What would you do differently with more time?** Automate the cleaning pipeline as a reusable script and add cost/marketing data for true profitability analysis.
9. **How is your project different from a typical portfolio project?** It documents every business question with actual computed results rather than generic dashboards, and every cleaning decision is logged with reasoning, not just applied silently.
10. **What's the single most important business finding?** That aggregate profitability (11.6% margin) hides a real problem: a quarter of transactions individually lose money, mainly from over-discounting.

---

## 20 Technical Questions

1. **Q: How did you handle date columns during cleaning?**
   A: They were stored as text with a full timestamp (e.g. `"2011-01-07 00:00:00.000"`). I used `pd.to_datetime()` and extracted just the date portion, since the time component was always `00:00:00` and carried no information.

2. **Q: How did you detect and handle duplicate rows?**
   A: Checked `df.duplicated()` for full-row duplicates (zero found) and `df.duplicated(subset=['Order.ID','Product.ID'])` for business-key duplicates (38 found). I inspected those 38 manually and confirmed they were legitimate repeat line items, not errors, so I kept them.

3. **Q: How did you identify outliers?**
   A: Used the IQR method (values beyond Q1-1.5×IQR or Q3+1.5×IQR) on Sales and Profit. Found 5,655 and 9,755 outlier rows respectively, but on inspection these were genuine high-value/bulk transactions, not data errors, so none were removed — this was documented rather than acted on.

4. **Q: What's the difference between how you handled missing values vs. inconsistent values?**
   A: There were zero missing values in this dataset, so that wasn't an issue. Inconsistent values (like the 457 Product ID/Name mismatches) were handled by choosing the most frequent variant per ID as the canonical value.

5. **Q: Why did you rename columns from dots to underscores?**
   A: Dots in column names (e.g. `Order.ID`) cause problems in SQL (interpreted as table.column syntax) and in DAX. Renaming to `Order_ID` avoided that entirely.

6. **Q: What Python libraries did you use and why?**
   A: Pandas for data manipulation, Matplotlib/Seaborn for visualization — a standard, widely-supported stack that keeps the notebooks reproducible without exotic dependencies.

7. **Q: How did you compute Profit Margin %?**
   A: `Profit / Sales * 100`, computed per line item, with `Sales.replace(0, NaN)` to avoid a divide-by-zero error on the one row with zero Sales.

8. **Q: What's the difference between Sales and Profit in this dataset?**
   A: Sales is total transaction revenue for that line item; Profit is what's left after costs — Profit can be negative (a loss), Sales can't (except the one zero-value adjustment row).

9. **Q: How did you verify your data cleaning didn't lose or corrupt data?**
   A: Compared row counts before and after cleaning (both 51,290) and reconciled aggregate Sales/Profit totals between the raw computation and the cleaned dataset.

10. **Q: What derived columns did you add and why?**
    A: `Order_Year`, `Order_Month`, `Order_YearMonth` for time-based grouping, and `Profit_Margin_Pct` since margin analysis was central to the business questions.

11. **Q: How would you scale this cleaning process to a larger dataset (millions of rows)?**
    A: Move from Pandas in-memory processing to a database-native approach (SQL-based cleaning, or a distributed engine like Spark) since Pandas holds the whole dataset in memory.

12. **Q: What's the Pareto analysis you did, and how?**
    A: Checked whether a small share of customers drives most revenue — sorted customers by total sales, computed cumulative sales percentage, and found the top 20% of customers (974 of 4,873) contribute 50.5% of total sales.

13. **Q: How did you compute correlation between Discount and Profit?**
    A: Used Pandas' `.corr()` method (Pearson correlation) between the Discount and Profit columns — result was -0.32, a moderate negative relationship.

14. **Q: Why use IQR instead of standard deviation for outlier detection?**
    A: IQR is more robust to skewed distributions — Sales and Profit are heavily right-skewed (a few very large orders), so a standard-deviation-based method would flag far more "outliers" than IQR does.

15. **Q: How did you generate the charts in your notebooks — what made each one "necessary" rather than decorative?**
    A: Every chart was built specifically to answer one of the 16 predefined business questions (e.g. "which sub-categories are underperforming" → sub-category profit bar chart) — I didn't generate charts without a specific question driving them.

16. **Q: What would break if you ran this pipeline on next year's data (2015)?**
    A: The Dim_Date table and yearly aggregation logic would extend automatically, but the Product ID standardization logic assumes historical name-frequency patterns — new products would need the same mismatch check re-run.

17. **Q: How did you handle the Chinese-language column (记录数)?**
    A: Identified that every value equaled 1 (a Tableau "record count" helper field with no analytical content) and dropped it — didn't need to translate or interpret it further since its lack of variance made its purpose clear.

18. **Q: What Python/Pandas functions did you rely on most?**
    A: `groupby().agg()` for aggregation, `pd.to_datetime()` for date handling, `.corr()` for correlation, `pd.cut()`/`pd.qcut()` for binning (discount bands, customer sales quartiles), and `.duplicated()` for integrity checks.

19. **Q: How did you validate that your cleaned CSV and cleaned Excel files matched?**
    A: Both were written from the same in-memory DataFrame in the same script execution — since I generate them at the same point in the pipeline, they're guaranteed identical.

20. **Q: What's one thing in your cleaning process you'd flag as a judgment call rather than an objective fact?**
    A: Standardizing Product.Name to the *most frequent* variant per Product.ID is a reasonable default, but not necessarily "correct" — without a product master list, there's no ground truth for which spelling is actually right.

---

## 20 SQL Questions

1. **Q: Why did you design a star schema instead of a single denormalized table?**
   A: Normalization avoids repeating customer/product/location attributes on every one of 51,290 rows, keeps updates to dimension data (like fixing a product name) in one place, and lets indexed joins on small dimension tables outperform scanning a wide flat table repeatedly.

2. **Q: What's the grain of your fact_sales table?**
   A: One row per product line item within an order — matching the source data's `Row_ID` granularity exactly, so no aggregation happens during load.

3. **Q: Why use a staging table instead of loading directly into the star schema?**
   A: The fact table needs a surrogate `location_id` that doesn't exist in the flat cleaned CSV — the staging table holds the flat data so I can generate that surrogate key in `dim_location` first, then join staging back to it when populating `fact_sales`.

4. **Q: Write a query to find the top 3 customers by sales in each region.**
   A: Using `DENSE_RANK() OVER (PARTITION BY region ORDER BY SUM(sales) DESC)` wrapped in a subquery, filtered to `WHERE sales_rank <= 3` — implemented in `06_Advanced_Analysis.sql`.

5. **Q: What's the difference between RANK, DENSE_RANK, and ROW_NUMBER, and which did you use?**
   A: RANK leaves gaps after ties, DENSE_RANK doesn't, ROW_NUMBER never ties. I used DENSE_RANK for top-N-per-group queries (top customers per region) since I wanted true rank position without gaps if two customers tied.

6. **Q: How did you calculate year-over-year growth in SQL?**
   A: A CTE aggregating sales per year, then `LAG(sales) OVER (ORDER BY year)` to get the prior year's value, then `(sales - prev)/prev * 100`.

7. **Q: What's a CTE and why did you use one instead of a subquery?**
   A: A Common Table Expression (`WITH ... AS (...)`) — I used them for readability when a query needed the same aggregated result reused multiple times (e.g. yearly totals used for both the raw values and the YoY calculation).

8. **Q: Explain a query using HAVING vs WHERE in your project.**
   A: `WHERE` filters rows before aggregation; `HAVING` filters after. I used `HAVING SUM(f.profit) < 0` to find loss-making products — you can't filter on an aggregate result with `WHERE`.

9. **Q: How did you find products with high sales but low profit using SQL?**
   A: A `HAVING` clause comparing each product's summed sales/profit against subqueries computing the dataset-wide average sales-per-product and average profit-per-product.

10. **Q: What window function did you use for customer segmentation?**
    A: `NTILE(4)` to split customers into sales quartiles for a simplified tier segmentation.

11. **Q: How would you check for orphaned foreign keys after loading your star schema?**
    A: `LEFT JOIN` from `fact_sales` to each dimension table and check `WHERE dimension.key IS NULL` — included explicitly in `04_Data_Validation.sql`.

12. **Q: What indexes did you create and why?**
    A: Indexes on `order_id`, `order_date`, `customer_id`, and `product_id` in `fact_sales` — these are the columns most frequently filtered or joined on in the analysis queries.

13. **Q: Explain the CASE statement you used for discount banding.**
    A: A `CASE WHEN discount = 0 THEN '0%' WHEN discount <= 0.10 THEN '1-10%' ...` structure to bucket the continuous Discount column into readable bands for aggregate profit/margin comparison.

14. **Q: What's a correlated subquery, and where did you use one?**
    A: A subquery that references a column from the outer query, re-evaluated per outer row. I used one to find each customer's most recent order and check if it was loss-making — `WHERE f.order_date = (SELECT MAX(...) WHERE f2.customer_id = f.customer_id)`.

15. **Q: How did you compute a running total of sales in SQL?**
    A: `SUM(sales) OVER (ORDER BY year_month)` — a window function without a `PARTITION BY`, so it accumulates across the whole ordered result set.

16. **Q: Why did you mark all fact-to-dimension relationships as many-to-one, single-direction?**
    A: It's the standard star-schema pattern — it avoids ambiguous filter propagation and keeps query plans predictable, since dimensions always filter the fact table, never the reverse.

17. **Q: What would happen if you ran your fact_sales INSERT before populating the dimension tables?**
    A: It would fail — the foreign key constraints on `customer_id`, `product_id`, `location_id`, and `order_date` require matching rows to already exist in the referenced dimension tables.

18. **Q: How did you validate your SQL totals matched your Python EDA totals?**
    A: Ran `SUM(sales)` and `SUM(profit)` on `fact_sales` and compared against the Pandas `.sum()` results from the same cleaned dataset — both landed at ~$12.64M sales / ~$1.47M profit.

19. **Q: What's the purpose of the WITH ROLLUP clause you used?**
    A: To get subtotal and grand-total rows automatically in a Category/Sub-Category drill-down query, instead of writing separate `GROUP BY` queries for each aggregation level.

20. **Q: If this database needed to support thousands of concurrent dashboard queries, what would you change?**
    A: Add appropriate composite indexes based on actual query patterns, consider a pre-aggregated summary table for the most common rollups (e.g. monthly sales by region), and potentially move heavy analytical queries to a read replica.

---

## 10 Power BI / DAX Questions

1. **Q: Why did you prefer measures over calculated columns?**
   A: Measures recalculate dynamically based on filter context (slicers, drill-through selections), while calculated columns compute once at load time and stay static — for anything the user interacts with (Total Sales under a Region filter, for example), a measure is required.

2. **Q: Explain your Total Sales measure.**
   A: `Total Sales = SUM(Fact_Sales[Sales])` — a simple aggregation, but every other measure that needs sales (margin, growth, average order value) references this one instead of re-summing, so there's a single source of truth.

3. **Q: How does your Sales Growth % measure work?**
   A: It uses `SAMEPERIODLASTYEAR(Dim_Date[Date])` inside `CALCULATE` to get the prior year's sales, then computes `(Total Sales - Previous Year Sales) / Previous Year Sales`. This requires Dim_Date to be marked as an official Date Table.

4. **Q: Why did you use DIVIDE() instead of the / operator in your DAX?**
   A: `DIVIDE()` returns a safe default (0, or a specified alternate) instead of throwing an error when the denominator is zero — important because a filtered context (e.g. a customer with no orders in a given month) can easily produce a zero denominator.

5. **Q: How did you build a dynamic "Top Product" measure?**
   A: `CALCULATE(SELECTEDVALUE(Dim_Product[Product_Name]), TOPN(1, ALL(Dim_Product[Product_Name]), [Total Sales], DESC))` — this recalculates the top product for whatever filter context is currently active on the report page.

6. **Q: What is a Date Table in Power BI and why did you need one?**
   A: A dedicated table with one row per calendar date, marked via "Mark as Date Table," required for time-intelligence functions like `SAMEPERIODLASTYEAR` and `TOTALYTD` to work correctly — I built mine with `CALENDAR()`.

7. **Q: Why single-direction relationships instead of bidirectional?**
   A: Bidirectional filtering can create ambiguous or unintended filter propagation across a star schema with multiple dimensions, especially once several dimension tables are involved — single-direction from dimension to fact is the safer, standard pattern.

8. **Q: How did you design conditional formatting for the Profit Margin Status?**
   A: A `SWITCH(TRUE(), ...)` DAX measure bucketing margin into "Good" (≥15%), "Average" (5-15%), and "At Risk" (<5%) — used to drive conditional formatting colors on tables/cards.

9. **Q: What visuals did you choose for the Profitability & Recommendations page, and why?**
   A: A loss-making products/sub-categories table, a discount-band-vs-profit bar chart, and a high-sales-low-profit products table — each one directly surfaces one of the report's core findings rather than being generic.

10. **Q: How would you handle a slow-loading Power BI report with this data model?**
    A: Check for unnecessary bidirectional relationships, replace any calculated columns doing row-by-row logic with measures, verify Import mode vs DirectQuery is appropriate, and consider aggregating at a coarser grain if visual-level detail doesn't need line-item precision.

---

## 10 Business / Analytics Questions

1. **Q: How do you decide whether a finding is "actionable" versus just interesting?**
   A: I check if it's tied to something the business can directly change (a discount policy, a product's pricing) with a clear before/after metric to track — the discount-profit relationship is actionable; a general observation about seasonality alone is less so without more context.

2. **Q: What's the difference between correlation and causation in your discount-profit finding?**
   A: My analysis shows discount and profit are correlated (-0.32) and that margin flips negative at high discount bands — but I didn't run a controlled test isolating discount as the sole cause, so I present it as a strong directional signal, not proven causation.

3. **Q: How would you prioritize which of your 6 recommendations to act on first?**
   A: I'd start with the discount cap — it's the lowest-effort, most directly controllable lever, and the data shows the clearest, most immediate profitability impact (margin turns negative above ~20-30% discount).

4. **Q: If leadership pushed back and said "our discounts drive volume, that's the point" — how would you respond?**
   A: I'd agree volume matters, but point to the data band-by-band — the 0-20% range still shows strong margin, it's specifically the 21%+ range that turns profit negative, so the recommendation isn't "stop discounting," it's "cap it below the threshold where it stops paying off."

5. **Q: How do you know your customer segmentation (Pareto/quartile) is meaningful and not just a data artifact?**
   A: The concentration (top 20% driving 50.5% of sales) is a well-known real-world pattern (Pareto principle) commonly seen in retail — it's consistent with expectations, not an unusual number that would suggest a data error.

6. **Q: What KPI would you track weekly if you owned this business?**
   A: % of loss-making line items — it's the single number that most directly reflects hidden profitability problems that aggregate revenue/profit totals can mask.

7. **Q: How would you measure whether your discount-cap recommendation actually worked?**
   A: Track average profit margin in the 21%+ discount band before and after the policy change, and monitor whether overall sales volume drops disproportionately (which would suggest the discount was doing necessary demand-generation work).

8. **Q: What's a risk in recommending a retention program for top customers without more data?**
   A: Without churn or satisfaction data, I don't actually know if top customers are at risk of leaving — the recommendation is based on revenue concentration risk, not confirmed churn signals, so it should be framed as "worth investigating," not a guaranteed win.

9. **Q: Why is Furniture a lower priority for growth investment despite solid sales?**
   A: Its profit-to-sales ratio is meaningfully worse than Technology or Office Supplies — $4.11M in sales returns only $285K profit (6.9% margin) versus Technology's $663K profit on $4.74M sales (14% margin) — so a dollar of growth investment returns less in Furniture.

10. **Q: How would you present the 24.5% loss-making-line-items finding to a non-technical stakeholder?**
    A: I'd say: "For every 4 items sold, roughly 1 of them actually loses the company money — even though our overall numbers look profitable, that's real margin being left on the table, mostly through discounting." Concrete framing over statistical language.
