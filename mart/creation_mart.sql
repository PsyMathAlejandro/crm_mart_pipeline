USE ROLE ACCOUNTADMIN;

USE WAREHOUSE COMPUTE_WH;

USE DATABASE SALES_ANALYTICS;


USE SCHEMA MART;

-- Dim Account
CREATE OR REPLACE TABLE dim_account (
    account_sk INT AUTOINCREMENT PRIMARY KEY,
    account_id STRING,
    account_name STRING,
    industry STRING,
    customer_segment STRING
);

INSERT INTO dim_account(account_id, account_name, industry, customer_segment)
SELECT DISTINCT account_id, account_name, industry, customer_segment
FROM staging.account_master_stg;

-- Dim Product
CREATE OR REPLACE TABLE dim_product (
    product_sk INT AUTOINCREMENT PRIMARY KEY,
    product_id STRING,
    product_name STRING,
    product_family STRING,
    list_price NUMBER(10,2)
);

INSERT INTO dim_product(product_id, product_name, product_family, list_price)
SELECT DISTINCT product_id, product_name, product_family, list_price
FROM staging.product_catalog_stg;

-- Dim Sales Rep
-- Dimensional table  SCD2
CREATE OR REPLACE TABLE dim_sales_rep (
    sales_rep_sk INT AUTOINCREMENT PRIMARY KEY,
    sales_rep_id STRING,
    rep_name STRING,
    manager_name STRING,
    territory STRING,
    hire_date DATE,
    start_date DATE DEFAULT CURRENT_DATE,
    end_date DATE,
    is_current BOOLEAN DEFAULT TRUE
);


INSERT INTO dim_sales_rep(sales_rep_id, rep_name, manager_name, territory, hire_date)
SELECT DISTINCT sales_rep_id, rep_name, manager_name, territory, hire_date
FROM staging.sales_rep_stg;

-- Dim Date
CREATE OR REPLACE TABLE dim_date (
    date_sk INT AUTOINCREMENT PRIMARY KEY,
    full_date DATE,
    year INT,
    month INT,
    day INT,
    quarter INT
);

INSERT INTO dim_date(full_date, year, month, day, quarter)
SELECT DISTINCT opty_close_date AS full_date,
       YEAR(opty_close_date) AS year,
       MONTH(opty_close_date) AS month,
       DAY(opty_close_date) AS day,
       QUARTER(opty_close_date) AS quarter
FROM staging.sales_orders_stg;


CREATE OR REPLACE TABLE fact_sales_orders (
    order_id STRING,
    opportunity_id STRING,
    account_sk INT,
    product_sk INT,
    sales_rep_sk INT,
    date_sk INT,
    quantity NUMBER,
    unit_price NUMBER(10,2),
    line_item_discount NUMBER(10,2),
    total_revenue NUMBER(18,2),
    net_revenue NUMBER(18,2)
);



INSERT INTO fact_sales_orders(order_id, opportunity_id, account_sk, product_sk, sales_rep_sk, date_sk,
                              quantity, unit_price, line_item_discount, total_revenue, net_revenue)
SELECT
    so.order_id,
    so.opportunity_id,
    da.account_sk,
    dp.product_sk,
    dsr.sales_rep_sk,
    dd.date_sk,
    so.quantity,
    so.unit_price,
    so.line_item_discount,
    so.quantity * so.unit_price AS total_revenue,
    so.quantity * so.unit_price - so.line_item_discount AS net_revenue
FROM staging.sales_orders_stg so
JOIN dim_account da ON so.account_id = da.account_id
JOIN dim_product dp ON so.product_id = dp.product_id
JOIN dim_sales_rep dsr ON so.sales_rep_id = dsr.sales_rep_id
JOIN dim_date dd ON so.opty_close_date = dd.full_date;
