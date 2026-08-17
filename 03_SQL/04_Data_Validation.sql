-- ============================================================
-- Global Superstore Sales & Profitability Analysis
-- 04_Data_Validation.sql
-- Purpose: Sanity-check the loaded star schema against expectations
-- ============================================================

USE global_superstore;

-- Row counts (expected: fact_sales = 51,290)
SELECT 'fact_sales'   AS table_name, COUNT(*) AS row_count FROM fact_sales
UNION ALL
SELECT 'dim_customer', COUNT(*) FROM dim_customer
UNION ALL
SELECT 'dim_product',  COUNT(*) FROM dim_product
UNION ALL
SELECT 'dim_location', COUNT(*) FROM dim_location
UNION ALL
SELECT 'dim_date',     COUNT(*) FROM dim_date;

-- Check for orphan foreign keys (should return 0 rows each)
SELECT 'orphan_customer' AS check_name, COUNT(*) AS issue_count
FROM fact_sales f LEFT JOIN dim_customer c ON f.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'orphan_product', COUNT(*)
FROM fact_sales f LEFT JOIN dim_product p ON f.product_id = p.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT 'orphan_location', COUNT(*)
FROM fact_sales f LEFT JOIN dim_location l ON f.location_id = l.location_id
WHERE l.location_id IS NULL
UNION ALL
SELECT 'orphan_date', COUNT(*)
FROM fact_sales f LEFT JOIN dim_date d ON f.order_date = d.date_id
WHERE d.date_id IS NULL;

-- Total Sales / Total Profit sanity check (compare against Python EDA results)
-- Expected: Total Sales ~ 12,642,905 | Total Profit ~ 1,467,457
SELECT
    ROUND(SUM(sales), 0)  AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers
FROM fact_sales;

-- Duplicate row_id check (should be 0)
SELECT row_id, COUNT(*) AS cnt
FROM fact_sales
GROUP BY row_id
HAVING COUNT(*) > 1;

-- Negative Sales / Quantity check (should be 0 rows)
SELECT COUNT(*) AS invalid_sales_or_qty
FROM fact_sales
WHERE sales < 0 OR quantity < 0;

-- Discount range check (should be between 0 and 1)
SELECT MIN(discount) AS min_discount, MAX(discount) AS max_discount
FROM fact_sales;

SELECT 'Validation complete' AS status;
