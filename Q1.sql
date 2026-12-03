USE ecommerce_analysis;

CREATE TABLE olist_customers_dataset (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);
describe olist_customers_dataset;

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';

USE ecommerce_analysis;

LOAD DATA LOCAL INFILE
'C:/Users/admin/Downloads/archive/olist_customers_dataset.csv'
INTO TABLE olist_customers_dataset
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM olist_customers_dataset;

select * from olist_customers_dataset limit 4;

#     step 1 : Chcek Null Values      -----
SELECT
    COUNT(*) AS total_rows,
    SUM(customer_id IS NULL) AS null_customer_id,
    SUM(customer_unique_id IS NULL) AS null_customer_unique_id,
    SUM(customer_zip_code_prefix IS NULL) AS null_customer_zip_code_prefix,
    SUM(customer_city IS NULL) AS null_customer_city,
    sum(customer_state is null) As null_Customer_State
FROM olist_customers_dataset;

-- Duplicate Check - Orders

--        STEP 2: Duplicate Check - Customers -----

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM olist_customers_dataset
GROUP BY customer_id
HAVING COUNT(*) > 1;

--          Step 3: Incorrect and Inconsistent Values             ---------
-- Check extra spaces in Customers

SELECT *
FROM olist_customers_dataset
WHERE LENGTH(customer_id) <> LENGTH(TRIM(customer_id))
   or LENGTH(customer_unique_id) <> LENGTH(TRIM(customer_unique_id))
   or LENGTH(customer_city) <> LENGTH(TRIM(customer_city))
   or LENGTH(customer_state) <> LENGTH(TRIM(customer_state));
   
-- Check Extra Spaces in Customer City

SELECT customer_city
FROM olist_customers_dataset
WHERE LENGTH(customer_city) <> LENGTH(TRIM(customer_city));

--     Step 4: Empty Strings Check -------
-- STEP 4: Check Empty Values in Customers

SELECT *
FROM olist_customers_dataset
WHERE TRIM(customer_id) = ''
   OR TRIM(customer_unique_id) = ''
   OR TRIM(customer_city) = ''
   OR TRIM(customer_state) = '';
   
SELECT *
FROM olist_customers_dataset
WHERE LOWER(TRIM(customer_city)) = 'null';
