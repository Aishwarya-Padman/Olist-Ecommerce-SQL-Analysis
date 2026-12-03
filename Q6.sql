USE ecommerce_analysis;

CREATE TABLE olist_sellers_dataset (
    seller_id VARCHAR(50),
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

LOAD DATA LOCAL INFILE
'C:/Users/admin/Downloads/archive/olist_sellers_dataset.csv'
INTO TABLE olist_sellers_dataset
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*)
FROM olist_sellers_dataset ;

# Check Null values 
SELECT
    COUNT(*) AS total_rows,
    SUM(seller_id IS NULL) AS null_seller_id,
    SUM(seller_zip_code_prefix IS NULL) AS null_zip_code,
    SUM(seller_city IS NULL) AS null_city,
    SUM(seller_state IS NULL) AS null_state
FROM olist_sellers_dataset;

--          Step 3: Incorrect and Inconsistent Values             ---------

-- Duplicate Check - Sellers

SELECT
    seller_id,
    COUNT(*) AS duplicate_count
FROM olist_sellers_dataset
GROUP BY seller_id
HAVING COUNT(*) > 1;


-- Check Extra Spaces in Seller City

SELECT seller_city
FROM olist_sellers_dataset
WHERE LENGTH(seller_city) <> LENGTH(TRIM(seller_city));



-- Check extra spaces in Sellers

SELECT *
FROM olist_sellers_dataset
WHERE LENGTH(seller_id) <> LENGTH(TRIM(seller_id))
   or LENGTH(seller_city) <> LENGTH(TRIM(seller_city))
   or LENGTH(seller_state) <> LENGTH(TRIM(seller_state));

