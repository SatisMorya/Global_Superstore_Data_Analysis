-- ============================================================
-- Global Superstore Sales & Profitability Analysis
-- 02_Create_Table.sql
-- Purpose: Create a star-schema analytical data model
--
-- Design notes (Hinglish):
-- Ek single flat table use karne ke bajaye, hum star schema
-- follow kar rahe hain: ek Fact table (fact_sales) jo saari
-- measures (Sales, Profit, Quantity, Discount) rakhti hai,
-- aur alag-alag Dimension tables (customer, product, location,
-- date) jo descriptive attributes rakhti hain.
-- Isse queries fast, maintainable aur Power BI-ready hoti hain.
-- ============================================================

USE global_superstore;

-- ------------------------------------------------------------
-- DIMENSION: dim_customer
-- ------------------------------------------------------------
DROP TABLE IF EXISTS dim_customer;
CREATE TABLE dim_customer (
    customer_id     VARCHAR(20)  PRIMARY KEY,
    customer_name   VARCHAR(150) NOT NULL,
    segment         VARCHAR(30)  NOT NULL
);

-- ------------------------------------------------------------
-- DIMENSION: dim_product
-- ------------------------------------------------------------
DROP TABLE IF EXISTS dim_product;
CREATE TABLE dim_product (
    product_id      VARCHAR(30)  PRIMARY KEY,
    product_name    VARCHAR(255) NOT NULL,
    category        VARCHAR(50)  NOT NULL,
    sub_category    VARCHAR(50)  NOT NULL
);

-- ------------------------------------------------------------
-- DIMENSION: dim_location
-- Composite natural key on (country, state, city) since the
-- source data has no native location ID.
-- ------------------------------------------------------------
DROP TABLE IF EXISTS dim_location;
CREATE TABLE dim_location (
    location_id     INT AUTO_INCREMENT PRIMARY KEY,
    country         VARCHAR(100) NOT NULL,
    state           VARCHAR(100) NOT NULL,
    city            VARCHAR(100) NOT NULL,
    region          VARCHAR(50)  NOT NULL,
    market          VARCHAR(30)  NOT NULL,
    market2         VARCHAR(30)  NOT NULL,
    UNIQUE KEY uq_location (country, state, city, region)
);

-- ------------------------------------------------------------
-- DIMENSION: dim_date
-- Standard date dimension, populated from distinct order dates.
-- ------------------------------------------------------------
DROP TABLE IF EXISTS dim_date;
CREATE TABLE dim_date (
    date_id         DATE PRIMARY KEY,
    day             INT NOT NULL,
    month           INT NOT NULL,
    month_name      VARCHAR(15) NOT NULL,
    quarter         INT NOT NULL,
    year            INT NOT NULL,
    year_month      VARCHAR(7)  NOT NULL,   -- e.g. 2011-01
    day_name        VARCHAR(15) NOT NULL
);

-- ------------------------------------------------------------
-- FACT: fact_sales
-- Grain: one row = one product line item within one order
-- (matches the grain of the source Row_ID in the raw dataset)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS fact_sales;
CREATE TABLE fact_sales (
    row_id          INT PRIMARY KEY,
    order_id        VARCHAR(30)  NOT NULL,
    order_date      DATE NOT NULL,
    ship_date       DATE NOT NULL,
    ship_mode       VARCHAR(30)  NOT NULL,
    order_priority  VARCHAR(20)  NOT NULL,
    customer_id     VARCHAR(20)  NOT NULL,
    product_id      VARCHAR(30)  NOT NULL,
    location_id     INT          NOT NULL,
    sales           DECIMAL(12,2) NOT NULL,
    quantity        INT NOT NULL,
    discount        DECIMAL(5,2) NOT NULL,
    profit          DECIMAL(12,4) NOT NULL,
    shipping_cost   DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_fact_customer FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id),
    CONSTRAINT fk_fact_product  FOREIGN KEY (product_id)  REFERENCES dim_product(product_id),
    CONSTRAINT fk_fact_location FOREIGN KEY (location_id) REFERENCES dim_location(location_id),
    CONSTRAINT fk_fact_date     FOREIGN KEY (order_date)  REFERENCES dim_date(date_id),

    INDEX idx_order_id (order_id),
    INDEX idx_order_date (order_date),
    INDEX idx_customer (customer_id),
    INDEX idx_product (product_id)
);

SELECT 'All star-schema tables created successfully' AS status;
