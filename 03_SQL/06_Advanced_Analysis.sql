-- ============================================================
-- Global Superstore Sales & Profitability Analysis
-- 06_Advanced_Analysis.sql
-- Purpose: Advanced SQL techniques - Window/Ranking functions,
--          CTEs, subqueries, correlated queries
-- ============================================================

USE global_superstore;

-- ============================================================
-- 1. RANK products within each Category by total profit
-- ============================================================
WITH product_profit AS (
    SELECT p.category, p.product_name, SUM(f.profit) AS total_profit
    FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
    GROUP BY p.category, p.product_name
)
SELECT category, product_name, total_profit,
       RANK() OVER (PARTITION BY category ORDER BY total_profit DESC) AS profit_rank
FROM product_profit
QUALIFY profit_rank <= 5   -- MySQL 8.0.19+ supports QUALIFY-like via wrapping subquery if not supported
ORDER BY category, profit_rank;

-- NOTE: If your MySQL version does not support QUALIFY, use this equivalent:
-- SELECT * FROM (
--     SELECT category, product_name, total_profit,
--            RANK() OVER (PARTITION BY category ORDER BY total_profit DESC) AS profit_rank
--     FROM product_profit
-- ) ranked
-- WHERE profit_rank <= 5;


-- ============================================================
-- 2. Top 3 customers per Region by Sales (window function + filter)
-- ============================================================
SELECT * FROM (
    SELECT l.region, c.customer_name, SUM(f.sales) AS total_sales,
           DENSE_RANK() OVER (PARTITION BY l.region ORDER BY SUM(f.sales) DESC) AS sales_rank
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_id = c.customer_id
    JOIN dim_location l ON f.location_id = l.location_id
    GROUP BY l.region, c.customer_name
) ranked
WHERE sales_rank <= 3
ORDER BY region, sales_rank;


-- ============================================================
-- 3. Running total of Sales over time (cumulative revenue)
-- ============================================================
WITH monthly_sales AS (
    SELECT d.year_month, SUM(f.sales) AS sales
    FROM fact_sales f JOIN dim_date d ON f.order_date = d.date_id
    GROUP BY d.year_month
)
SELECT year_month, sales,
       SUM(sales) OVER (ORDER BY year_month) AS running_total_sales
FROM monthly_sales
ORDER BY year_month;


-- ============================================================
-- 4. Products that are Above-Average Sales but Below-Average Profit
--    (subquery-driven business risk check)
-- ============================================================
SELECT p.product_name,
       ROUND(SUM(f.sales),2) AS total_sales,
       ROUND(SUM(f.profit),2) AS total_profit
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_name
HAVING SUM(f.sales) > (SELECT AVG(sales_per_product) FROM (
                            SELECT SUM(sales) AS sales_per_product
                            FROM fact_sales GROUP BY product_id
                        ) t)
   AND SUM(f.profit) < (SELECT AVG(profit_per_product) FROM (
                            SELECT SUM(profit) AS profit_per_product
                            FROM fact_sales GROUP BY product_id
                        ) t2)
ORDER BY total_sales DESC
LIMIT 20;


-- ============================================================
-- 5. Customer Lifetime Value tier using NTILE (quartile-based segmentation)
-- ============================================================
WITH customer_sales AS (
    SELECT customer_id, SUM(sales) AS total_sales
    FROM fact_sales
    GROUP BY customer_id
)
SELECT customer_id, total_sales,
       NTILE(4) OVER (ORDER BY total_sales) AS sales_quartile
FROM customer_sales
ORDER BY total_sales DESC
LIMIT 20;


-- ============================================================
-- 6. Region-wise contribution % to company Profit (window function)
-- ============================================================
SELECT l.region,
       ROUND(SUM(f.profit),2) AS region_profit,
       ROUND(SUM(f.profit) / SUM(SUM(f.profit)) OVER () * 100, 2) AS pct_of_total_profit
FROM fact_sales f JOIN dim_location l ON f.location_id = l.location_id
GROUP BY l.region
ORDER BY region_profit DESC;


-- ============================================================
-- 7. Month-over-Month Sales Growth using LAG (finer granularity than yearly)
-- ============================================================
WITH monthly AS (
    SELECT d.year_month, SUM(f.sales) AS sales
    FROM fact_sales f JOIN dim_date d ON f.order_date = d.date_id
    GROUP BY d.year_month
)
SELECT year_month, sales,
       LAG(sales) OVER (ORDER BY year_month) AS prev_month_sales,
       ROUND((sales - LAG(sales) OVER (ORDER BY year_month)) / LAG(sales) OVER (ORDER BY year_month) * 100, 2) AS mom_growth_pct
FROM monthly
ORDER BY year_month;


-- ============================================================
-- 8. Category + Sub-Category drill-down with CUBE-style rollup
-- ============================================================
SELECT
    COALESCE(p.category, 'ALL CATEGORIES') AS category,
    COALESCE(p.sub_category, 'ALL SUB-CATEGORIES') AS sub_category,
    ROUND(SUM(f.sales),2) AS total_sales,
    ROUND(SUM(f.profit),2) AS total_profit
FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category WITH ROLLUP;


-- ============================================================
-- 9. Correlated subquery: Customers whose latest order was a loss-making order
-- ============================================================
SELECT c.customer_name, f.order_id, f.order_date, f.profit
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
WHERE f.order_date = (
    SELECT MAX(f2.order_date)
    FROM fact_sales f2
    WHERE f2.customer_id = f.customer_id
)
AND f.profit < 0
ORDER BY f.order_date DESC
LIMIT 20;
