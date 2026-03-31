
USE ROLE ACCOUNTADMIN;

USE WAREHOUSE COMPUTE_WH;

USE DATABASE SALES_ANALYTICS;

USE SCHEMA STAGING;

CREATE OR REPLACE TABLE staging.account_master_stg (
    account_id STRING,
    account_name STRING,
    industry STRING,
    customer_segment STRING
);

-- Staging products
CREATE OR REPLACE TABLE staging.product_catalog_stg (
    product_id STRING,
    product_name STRING,
    product_family STRING,
    list_price NUMBER(10,2)
);

-- Staging reps
CREATE OR REPLACE TABLE staging.sales_rep_stg (
    sales_rep_id STRING,
    rep_name STRING,
    manager_name STRING,
    territory STRING,
    hire_date DATE
);

-- Staging order
CREATE OR REPLACE TABLE staging.sales_orders_stg (
    order_id STRING,
    opportunity_id STRING,
    account_id STRING,
    sales_rep_id STRING,
    opty_open_date DATE,
    opty_close_date DATE,
    product_id STRING,
    quantity NUMBER,
    unit_price NUMBER(10,2),
    line_item_discount NUMBER(10,2)
);


-- Account
INSERT INTO staging.account_master_stg
SELECT *
FROM raw.account_master_extract;

-- Product
INSERT INTO staging.product_catalog_stg
SELECT *
FROM raw.product_catalog_extract;

-- Sales Rep
INSERT INTO staging.sales_rep_stg
SELECT 
    sales_rep_id,
    rep_name,
    manager_name,
    territory,
    TO_DATE(hire_date) AS hire_date
FROM raw.sales_rep_master_extract;

-- Sales Orders
INSERT INTO staging.sales_orders_stg
SELECT
    order_id,
    opportunity_id,
    account_id,
    sales_rep_id,
    TO_DATE(opty_open_date) AS opty_open_date,
    TO_DATE(opty_close_date) AS opty_close_date,
    product_id,
    CAST(quantity AS NUMBER) AS quantity,
    CAST(unit_price AS NUMBER(10,2)) AS unit_price,
    CAST(line_item_discount AS NUMBER(10,2)) AS line_item_discount
FROM raw.sales_orders_extract;
