-- ============================================================
-- Global Superstore Sales & Profitability Analysis
-- 05_Analysis_Queries.sql
-- Purpose: Core business analysis queries (Sales, Profit,
--          Customers, Products, Shipping, Discount, Time)
-- ============================================================

USE global_superstore;

-- ============================================================
-- SECTION A: SALES
-- ============================================================

-- A1. Total Sales
SELECT ROUND(SUM(sales),2) AS total_sales FROM fact_sales;

-- A2. Monthly Sales
SELECT d.year, d.month, d.month_name, ROUND(SUM(f.sales),2) AS monthly_sales
FROM fact_sales f
JOIN dim_date d ON f.order_date = d.date_id
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;

-- A3. Yearly Sales
SELECT d.year, ROUND(SUM(f.sales),2) AS yearly_sales
FROM fact_sales f JOIN dim_date d ON f.order_date = d.date_id
GROUP BY d.year
ORDER BY d.year;

-- A4. Sales Growth (Year-over-Year) using window function
WITH yearly AS (
    SELECT d.year, SUM(f.sales) AS sales
    FROM fact_sales f JOIN dim_date d ON f.order_date = d.date_id
    GROUP BY d.year
)
SELECT year, sales,
       LAG(sales) OVER (ORDER BY year) AS prev_year_sales,
       ROUND((sales - LAG(sales) OVER (ORDER BY year)) / LAG(sales) OVER (ORDER BY year) * 100, 2) AS yoy_growth_pct
FROM yearly
ORDER BY year;

-- A5. Sales by Region
SELECT l.region, ROUND(SUM(f.sales),2) AS total_sales
FROM fact_sales f JOIN dim_location l ON f.location_id = l.location_id
GROUP BY l.region
ORDER BY total_sales DESC;

-- A6. Sales by Country (Top 15)
SELECT l.country, ROUND(SUM(f.sales),2) AS total_sales
FROM fact_sales f JOIN dim_location l ON f.location_id = l.location_id
GROUP BY l.country
ORDER BY total_sales DESC
LIMIT 15;

-- A7. Sales by Category
SELECT p.category, ROUND(SUM(f.sales),2) AS total_sales
FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category
ORDER BY total_sales DESC;

-- A8. Sales by Sub-Category
SELECT p.sub_category, ROUND(SUM(f.sales),2) AS total_sales
FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.sub_category
ORDER BY total_sales DESC;


-- ============================================================
-- SECTION B: PROFIT
-- ============================================================

-- B1. Total Profit
SELECT ROUND(SUM(profit),2) AS total_profit FROM fact_sales;

-- B2. Overall Profit Margin %
SELECT ROUND(SUM(profit)/SUM(sales)*100, 2) AS profit_margin_pct
FROM fact_sales;

-- B3. Profit by Category
SELECT p.category, ROUND(SUM(f.profit),2) AS total_profit,
       ROUND(SUM(f.profit)/SUM(f.sales)*100,2) AS margin_pct
FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category
ORDER BY total_profit DESC;

-- B4. Profit by Region
SELECT l.region, ROUND(SUM(f.profit),2) AS total_profit
FROM fact_sales f JOIN dim_location l ON f.location_id = l.location_id
GROUP BY l.region
ORDER BY total_profit DESC;

-- B5. Loss-making Products (using HAVING)
SELECT p.product_name, ROUND(SUM(f.profit),2) AS total_profit
FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_name
HAVING SUM(f.profit) < 0
ORDER BY total_profit ASC
LIMIT 20;

-- B6. Profitability by Customer Segment
SELECT c.segment,
       ROUND(SUM(f.sales),2) AS total_sales,
       ROUND(SUM(f.profit),2) AS total_profit,
       ROUND(SUM(f.profit)/SUM(f.sales)*100,2) AS margin_pct
FROM fact_sales f JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY total_profit DESC;


-- ============================================================
-- SECTION C: CUSTOMERS
-- ============================================================

-- C1. Total Customers
SELECT COUNT(DISTINCT customer_id) AS total_customers FROM fact_sales;

-- C2. Top 10 Customers by Sales
SELECT c.customer_name, ROUND(SUM(f.sales),2) AS total_sales, ROUND(SUM(f.profit),2) AS total_profit
FROM fact_sales f JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY total_sales DESC
LIMIT 10;

-- C3. Customer Sales Contribution % (window function)
SELECT c.customer_name,
       ROUND(SUM(f.sales),2) AS customer_sales,
       ROUND(SUM(f.sales) / SUM(SUM(f.sales)) OVER () * 100, 3) AS pct_of_total_sales
FROM fact_sales f JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.customer_name
ORDER BY customer_sales DESC
LIMIT 10;

-- C4. Customer Segmentation using CASE (by total spend)
SELECT
    CASE
        WHEN total_sales >= 6000 THEN 'Top'
        WHEN total_sales >= 2700 THEN 'High'
        WHEN total_sales >= 1200 THEN 'Medium'
        ELSE 'Low'
    END AS customer_tier,
    COUNT(*) AS num_customers,
    ROUND(AVG(total_sales),2) AS avg_sales
FROM (
    SELECT customer_id, SUM(sales) AS total_sales
    FROM fact_sales
    GROUP BY customer_id
) t
GROUP BY customer_tier
ORDER BY avg_sales DESC;


-- ============================================================
-- SECTION D: PRODUCTS
-- ============================================================

-- D1. Top 10 Products by Sales
SELECT p.product_name, ROUND(SUM(f.sales),2) AS total_sales
FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sales DESC
LIMIT 10;

-- D2. Bottom 10 Products by Sales
SELECT p.product_name, ROUND(SUM(f.sales),2) AS total_sales
FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sales ASC
LIMIT 10;

-- D3. Most Profitable Products (Top 10)
SELECT p.product_name, ROUND(SUM(f.profit),2) AS total_profit
FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_profit DESC
LIMIT 10;

-- D4. Loss-making Products (Bottom 10 by profit)
SELECT p.product_name, ROUND(SUM(f.profit),2) AS total_profit
FROM fact_sales f JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_profit ASC
LIMIT 10;


-- ============================================================
-- SECTION E: SHIPPING
-- ============================================================

-- E1. Shipping Mode Usage
SELECT ship_mode, COUNT(DISTINCT order_id) AS order_count
FROM fact_sales
GROUP BY ship_mode
ORDER BY order_count DESC;

-- E2. Sales by Shipping Mode
SELECT ship_mode, ROUND(SUM(sales),2) AS total_sales
FROM fact_sales
GROUP BY ship_mode
ORDER BY total_sales DESC;

-- E3. Profit by Shipping Mode
SELECT ship_mode, ROUND(SUM(profit),2) AS total_profit,
       ROUND(SUM(profit)/SUM(sales)*100,2) AS margin_pct
FROM fact_sales
GROUP BY ship_mode
ORDER BY total_profit DESC;


-- ============================================================
-- SECTION F: DISCOUNT
-- ============================================================

-- F1. Discount vs Sales & Profit (banded using CASE)
SELECT
    CASE
        WHEN discount = 0 THEN '0%'
        WHEN discount <= 0.10 THEN '1-10%'
        WHEN discount <= 0.20 THEN '11-20%'
        WHEN discount <= 0.30 THEN '21-30%'
        WHEN discount <= 0.50 THEN '31-50%'
        ELSE '51%+'
    END AS discount_band,
    COUNT(*) AS line_items,
    ROUND(SUM(sales),2) AS total_sales,
    ROUND(SUM(profit),2) AS total_profit,
    ROUND(AVG(profit/NULLIF(sales,0))*100,2) AS avg_margin_pct
FROM fact_sales
GROUP BY discount_band
ORDER BY MIN(discount);

-- F2. High discount vs low profitability check
SELECT
    CASE WHEN discount >= 0.20 THEN 'High Discount (>=20%)' ELSE 'Low Discount (<20%)' END AS discount_group,
    ROUND(AVG(profit),2) AS avg_profit,
    ROUND(SUM(profit),2) AS total_profit,
    COUNT(*) AS line_items
FROM fact_sales
GROUP BY discount_group;


-- ============================================================
-- SECTION G: TIME
-- ============================================================

-- G1. Monthly Trend (all years combined)
SELECT d.month, d.month_name, ROUND(SUM(f.sales),2) AS total_sales
FROM fact_sales f JOIN dim_date d ON f.order_date = d.date_id
GROUP BY d.month, d.month_name
ORDER BY d.month;

-- G2. Yearly Trend
SELECT d.year, ROUND(SUM(f.sales),2) AS total_sales, ROUND(SUM(f.profit),2) AS total_profit
FROM fact_sales f JOIN dim_date d ON f.order_date = d.date_id
GROUP BY d.year
ORDER BY d.year;

-- G3. Year-over-Year Growth (CTE + window function, repeated for report use)
WITH yearly_totals AS (
    SELECT d.year, SUM(f.sales) AS sales, SUM(f.profit) AS profit
    FROM fact_sales f JOIN dim_date d ON f.order_date = d.date_id
    GROUP BY d.year
)
SELECT year, sales, profit,
       ROUND((sales - LAG(sales) OVER (ORDER BY year)) / LAG(sales) OVER (ORDER BY year) * 100, 2) AS sales_yoy_pct,
       ROUND((profit - LAG(profit) OVER (ORDER BY year)) / LAG(profit) OVER (ORDER BY year) * 100, 2) AS profit_yoy_pct
FROM yearly_totals
ORDER BY year;
