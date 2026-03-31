--Stage creation 
SALES_ANALYTICS.RAW.RAW_CSV_STAGE
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;


USE DATABASE SALES_ANALYTICS;
USE SCHEMA RAW;



-- Tables creation
CREATE OR REPLACE TABLE  sales_orders_extract(
    order_id              varchar    ,
    opportunity_id        varchar    ,
    account_id            varchar    ,
    sales_rep_id          varchar    ,
    opty_open_date        DATE       ,
    opty_close_date       DATE       ,
    product_id            varchar    ,
    quantity              NUMBER     ,
    unit_price            NUMBER     ,
    line_item_discount    NUMBER     ,
);


CREATE OR REPLACE TABLE account_master_extract(
    account_id          varchar,
    account_name        varchar,
    industry            varchar,
    customer_segment    varchar
);

CREATE OR REPLACE TABLE product_catalog_extract(
    product_id        varchar,
    product_name      varchar,
    product_family    varchar,
    list_price        NUMBER 
);

CREATE OR REPLACE TABLE sales_rep_master_extract(
    sales_rep_id    varchar,
    rep_name        varchar,
    manager_name    varchar,
    territory       varchar,
    hire_date       date   
);


SHOW TABLES IN SCHEMA RAW;

--Stage for upload files csv

CREATE OR REPLACE STAGE raw_csv_stage;SALES_ANALYTICS.RAW.RAW_CSV_STAGE;

-- insert values with csv files and sending to tables

COPY INTO account_master_extract
FROM @raw_csv_stage/account_master_extract.csv
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT * FROM ACCOUNT_MASTER_EXTRACT;


COPY INTO product_catalog_extract
FROM @raw_csv_stage/product_catalog_extract.csv
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT * FROM PRODUCT_CATALOG_EXTRACT;

COPY INTO sales_rep_master_extract
FROM @raw_csv_stage/sales_rep_master_extract.csv
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT * FROM RAW.SALES_REP_MASTER_EXTRACT;

COPY INTO sales_orders_extract
FROM @raw_csv_stage/sales_orders_extract.csv
FILE_FORMAT = (TYPE = CSV SKIP_HEADER = 1);

SELECT * FROM SALES_ORDERS_EXTRACT;
