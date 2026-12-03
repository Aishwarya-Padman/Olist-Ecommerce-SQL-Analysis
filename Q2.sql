USE ecommerce_analysis;

CREATE TABLE olist_order_items_dataset (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date VARCHAR(30),
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);

LOAD DATA LOCAL INFILE
'C:/Users/admin/Downloads/archive/olist_order_items_dataset.csv'
INTO TABLE olist_order_items_dataset
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*)
FROM olist_order_items_dataset;

# Check Null Values 
SELECT
    COUNT(*) AS total_rows,
    SUM(order_id IS NULL) AS null_order_id,
    SUM(order_item_id IS NULL) AS null_item_id,
    SUM(product_id IS NULL) AS null_product_id,
    SUM(seller_id IS NULL) AS null_seller_id,
    SUM(price IS NULL) AS null_price,
    SUM(freight_value IS NULL) AS null_freight
FROM olist_order_items_dataset;

-- Duplicate Check - Order Items

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM olist_order_items_dataset
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

--          Step 3: Incorrect and Inconsistent Values             ---------
-- Check Negative Price and Freight Values

SELECT *
FROM olist_order_items_dataset
WHERE price < 0
   or freight_value < 0;
   
-- Check extra spaces in Order Items

SELECT *
FROM olist_order_items_dataset
WHERE LENGTH(order_id) <> LENGTH(TRIM(order_id))
   or LENGTH(product_id) <> LENGTH(TRIM(product_id))
   or LENGTH(seller_id) <> LENGTH(TRIM(seller_id))
   or LENGTH(shipping_limit_date) <> LENGTH(TRIM(shipping_limit_date));
   
   -- STEP 4: Check Empty Values in Customers

-- Check Empty Values in Orders

SELECT *
FROM olist_order_items_dataset
WHERE TRIM(order_id) = ''
   OR TRIM(product_id) = ''
   OR TRIM(seller_id) = ''
   OR TRIM(shipping_limit_date) = '';
   
      -- STEP 5: Date Format Validation    ------

-- Check date values in Order Items

SELECT shipping_limit_date
FROM olist_order_items_dataset
LIMIT 10;





-- Preview DateTime Conversion - Order Items

SELECT
    shipping_limit_date,

    STR_TO_DATE(
        shipping_limit_date,
        '%Y-%m-%d %H:%i:%s'
    ) AS converted_shipping_date

FROM olist_order_items_dataset
LIMIT 10;

-- STEP 7: Verify DateTime Conversion

-- Create new DATETIME column in Order Items

ALTER TABLE olist_order_items_dataset
ADD COLUMN shipping_limit_datetime DATETIME;

DESCRIBE olist_order_items_dataset;

-- STEP 9: Convert Shipping Limit Date



UPDATE olist_order_items_dataset
SET shipping_limit_datetime =
    STR_TO_DATE(
        shipping_limit_date,
        '%Y-%m-%d %H:%i:%s'
    );
-- Verify DateTime Conversion

SELECT
    shipping_limit_date,
    shipping_limit_datetime
FROM olist_order_items_dataset
LIMIT 10;

-- Check failed date conversions in Order Items

SELECT
    SUM(
        shipping_limit_date IS NOT NULL
        AND TRIM(shipping_limit_date) <> ''
        AND shipping_limit_datetime IS NULL
    ) AS failed_conversions
FROM olist_order_items_dataset;


--  Check Order Items and Products Relationship

SELECT COUNT(*) AS unmatched_records
FROM olist_order_items_dataset oi
LEFT JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

--    Check Order Items and Sellers Relationship

SELECT COUNT(*) AS unmatched_records
FROM olist_order_items_dataset oi
LEFT JOIN olist_sellers_dataset s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;