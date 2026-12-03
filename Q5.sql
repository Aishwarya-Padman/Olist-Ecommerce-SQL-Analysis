USE ecommerce_analysis;

CREATE TABLE olist_products_dataset (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

LOAD DATA LOCAL INFILE
'C:/Users/admin/Downloads/archive/olist_products_dataset.csv'
INTO TABLE olist_products_dataset
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*)
FROM olist_products_dataset;

# Check Null values
SELECT
    COUNT(*) AS total_rows,
    SUM(product_id IS NULL) AS null_product_id,
    SUM(product_category_name IS NULL) AS null_category,
    SUM(product_weight_g IS NULL) AS null_weight,
    SUM(product_length_cm IS NULL) AS null_length,
    SUM(product_height_cm IS NULL) AS null_height,
    SUM(product_width_cm IS NULL) AS null_width
FROM olist_products_dataset;

--          Step 3: Incorrect and Inconsistent Values             ---------

-- Duplicate Check - Products

SELECT
    product_id,
    COUNT(*) AS duplicate_count
FROM olist_products_dataset
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Check extra spaces in Products

SELECT *
FROM olist_products_dataset
WHERE LENGTH(product_id) <> LENGTH(TRIM(product_id))
   or LENGTH(product_category_name) <> LENGTH(TRIM(product_category_name));

-- Check Extra Spaces in Product Category

SELECT product_category_name
FROM olist_products_dataset
WHERE LENGTH(product_category_name) <> LENGTH(TRIM(product_category_name));

      -- STEP 4: Check Empty Values in Customers

-- Check Empty Values in Products

SELECT *
FROM olist_products_dataset
WHERE TRIM(product_id) = '';
