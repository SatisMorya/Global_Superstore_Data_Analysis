-- ============================================================
-- Global Superstore Sales & Profitability Analysis
-- 03_Load_Data.sql
-- Purpose: Load cleaned CSV into a staging table, then populate
--          dimension tables and the fact table from staging.
--
-- Hinglish note: Cleaned CSV ko direct fact table mein load
-- nahi kar sakte kyunki fact table ko surrogate location_id
-- chahiye. Isliye pehle ek flat staging table banate hain,
-- CSV load karte hain, fir wahan se dimensions aur fact table
-- populate karte hain.
-- ============================================================

USE global_superstore;

-- ------------------------------------------------------------
-- STEP 1: Staging table (matches Global_Superstore_Cleaned.csv)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS staging_sales;
CREATE TABLE staging_sales (
    Category            VARCHAR(50),
    City                VARCHAR(100),
    Country             VARCHAR(100),
    Customer_ID          VARCHAR(20),
    Customer_Name         VARCHAR(150),
    Discount             DECIMAL(5,2),
    Market               VARCHAR(30),
    Order_Date            DATE,
    Order_ID              VARCHAR(30),
    Order_Priority         VARCHAR(20),
    Product_ID             VARCHAR(30),
    Product_Name            VARCHAR(255),
    Profit                DECIMAL(12,4),
    Quantity               INT,
    Region                 VARCHAR(50),
    Row_ID                  INT,
    Sales                   DECIMAL(12,2),
    Segment                 VARCHAR(30),
    Ship_Date                DATE,
    Ship_Mode                 VARCHAR(30),
    Shipping_Cost              DECIMAL(10,2),
    State                      VARCHAR(100),
    Sub_Category                VARCHAR(50),
    Year_                        INT,
    Market2                       VARCHAR(30),
    Order_Year                     INT,
    Order_Month                     INT,
    Order_MonthName                  VARCHAR(15),
    Order_YearMonth                   VARCHAR(7),
    Profit_Margin_Pct                  DECIMAL(10,4)
);

-- ------------------------------------------------------------
-- STEP 2: Load cleaned CSV (adjust path as per your machine,
-- and ensure `secure_file_priv` / local_infile settings allow it)
-- ------------------------------------------------------------
-- LOAD DATA LOCAL INFILE 'C:/path/to/Global_Superstore_Cleaned.csv'
-- INTO TABLE staging_sales
-- FIELDS TERMINATED BY ','
-- ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS
-- (Category, City, Country, Customer_ID, Customer_Name, Discount, Market,
--  Order_Date, Order_ID, Order_Priority, Product_ID, Product_Name, Profit,
--  Quantity, Region, Row_ID, Sales, Segment, Ship_Date, Ship_Mode,
--  Shipping_Cost, State, Sub_Category, Year_, Market2, Order_Year,
--  Order_Month, Order_MonthName, Order_YearMonth, Profit_Margin_Pct);

-- ------------------------------------------------------------
-- STEP 3: Populate dim_customer
-- ------------------------------------------------------------
INSERT INTO dim_customer (customer_id, customer_name, segment)
SELECT DISTINCT Customer_ID, Customer_Name, Segment
FROM staging_sales;

-- ------------------------------------------------------------
-- STEP 4: Populate dim_product
-- ------------------------------------------------------------
INSERT INTO dim_product (product_id, product_name, category, sub_category)
SELECT DISTINCT Product_ID, Product_Name, Category, Sub_Category
FROM staging_sales;

-- ------------------------------------------------------------
-- STEP 5: Populate dim_location
-- ------------------------------------------------------------
INSERT INTO dim_location (country, state, city, region, market, market2)
SELECT DISTINCT Country, State, City, Region, Market, Market2
FROM staging_sales;

-- ------------------------------------------------------------
-- STEP 6: Populate dim_date
-- ------------------------------------------------------------
INSERT INTO dim_date (date_id, day, month, month_name, quarter, year, year_month, day_name)
SELECT DISTINCT
    Order_Date,
    DAY(Order_Date),
    MONTH(Order_Date),
    Order_MonthName,
    QUARTER(Order_Date),
    Order_Year,
    Order_YearMonth,
    DAYNAME(Order_Date)
FROM staging_sales
WHERE Order_Date IS NOT NULL;

-- Also insert any Ship_Date values not already present as Order_Date
-- (dim_date must cover ship dates too since some BI visuals may filter by ship date)
INSERT IGNORE INTO dim_date (date_id, day, month, month_name, quarter, year, year_month, day_name)
SELECT DISTINCT
    Ship_Date,
    DAY(Ship_Date),
    MONTH(Ship_Date),
    MONTHNAME(Ship_Date),
    QUARTER(Ship_Date),
    YEAR(Ship_Date),
    DATE_FORMAT(Ship_Date, '%Y-%m'),
    DAYNAME(Ship_Date)
FROM staging_sales
WHERE Ship_Date IS NOT NULL;

-- ------------------------------------------------------------
-- STEP 7: Populate fact_sales (joins staging to dim_location
-- to resolve the surrogate location_id)
-- ------------------------------------------------------------
INSERT INTO fact_sales (
    row_id, order_id, order_date, ship_date, ship_mode, order_priority,
    customer_id, product_id, location_id, sales, quantity, discount,
    profit, shipping_cost
)
SELECT
    s.Row_ID,
    s.Order_ID,
    s.Order_Date,
    s.Ship_Date,
    s.Ship_Mode,
    s.Order_Priority,
    s.Customer_ID,
    s.Product_ID,
    l.location_id,
    s.Sales,
    s.Quantity,
    s.Discount,
    s.Profit,
    s.Shipping_Cost
FROM staging_sales s
JOIN dim_location l
  ON s.Country = l.country AND s.State = l.state
 AND s.City = l.city AND s.Region = l.region;

SELECT 'Data loaded into star schema successfully' AS status;
