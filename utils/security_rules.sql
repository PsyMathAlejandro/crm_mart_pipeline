USE ROLE ACCOUNTADMIN;

USE WAREHOUSE COMPUTE_WH;

USE DATABASE SALES_ANALYTICS;


CREATE ROLE sales_rep_role;
CREATE ROLE sales_manager_role;


GRANT ROLE sales_rep_role TO USER ana_flores;
GRANT ROLE sales_manager_role TO USER carlos_rey;


CREATE OR REPLACE TABLE security.sales_hierarchy AS
SELECT 
    sales_rep_id,
    UPPER(REPLACE(manager_name,' ','_')) AS manager_user
FROM mart.dim_sales_rep
WHERE manager_name IS NOT NULL;


CREATE OR REPLACE TABLE  security.user_sales_rep_map AS
SELECT
  UPPER(REPLACE(rep_name, ' ', '_')) AS snowflake_user,
  sales_rep_id
FROM mart.dim_sales_rep;

select * from security.sales_hierarchy;
select * from security.user_sales_rep_map;


SELECT 
    sales_rep_sk,
    UPPER(REPLACE(manager_name,' ','_')) AS manager_user
FROM mart.dim_sales_rep
WHERE manager_name IS NOT NULL;
SELECT sr.sales_rep_sk
FROM mart.dim_sales_rep sr
JOIN mart.dim_sales_rep mgr
    ON sr.manager_name = mgr.rep_name;

CREATE OR REPLACE ROW ACCESS POLICY rap_sales_orders
AS (sales_rep_sk NUMBER)
RETURNS BOOLEAN ->
    CASE
        -- Rep
        WHEN CURRENT_ROLE() = 'SALES_REP_ROLE'
            THEN sales_rep_sk IN (
                SELECT sales_rep_sk
                FROM security.user_sales_rep_map
                WHERE snowflake_user = CURRENT_USER()
            )

        -- Manager
        WHEN CURRENT_ROLE() = 'SALES_MANAGER_ROLE'
            THEN sales_rep_sk IN (
                SELECT sales_rep_sk
                FROM security.sales_hierarchy
                WHERE manager_user = CURRENT_USER()
            )

        ELSE FALSE
    END;


ALTER TABLE MART.fact_sales_orders
ADD ROW ACCESS POLICY rap_sales_orders
ON (sales_rep_sk );

