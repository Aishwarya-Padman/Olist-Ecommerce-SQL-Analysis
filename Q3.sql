USE ecommerce_analysis;

CREATE TABLE olist_order_payments_dataset (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);

LOAD DATA LOCAL INFILE
'C:/Users/admin/Downloads/archive/olist_order_payments_dataset.csv'
INTO TABLE olist_order_payments_dataset
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*)
FROM olist_order_payments_dataset;

# Check Null Values 
SELECT
    COUNT(*) AS total_rows,
    SUM(order_id IS NULL) AS null_order_id,
    SUM(payment_sequential IS NULL) AS null_sequential,
    SUM(payment_type IS NULL) AS null_payment_type,
    SUM(payment_installments IS NULL) AS null_installments,
    SUM(payment_value IS NULL) AS null_payment_value
FROM olist_order_payments_dataset;

-- Duplicate Check - Payments

SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS duplicate_count
FROM olist_order_payments_dataset
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

--          Step 3: Incorrect and Inconsistent Values             ---------
-- Check Payment Types

SELECT
    payment_type,
    COUNT(*) AS total_records
FROM olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_records DESC;

-- Check Invalid Payment Values

SELECT *
FROM olist_order_payments_dataset
WHERE payment_value < 0
   or payment_installments < 0
   or payment_sequential <= 0;

-- Check extra spaces in Payments

SELECT *
FROM olist_order_payments_dataset
WHERE LENGTH(order_id) <> LENGTH(TRIM(order_id))
   or LENGTH(payment_type) <> LENGTH(TRIM(payment_type));
   
      -- STEP 4: Check Empty Values in Customers

   -- Check Empty Values in Payments

SELECT *
FROM olist_order_payments_dataset
WHERE TRIM(order_id) = ''
   OR TRIM(payment_type) = '';
   
   
--  Check Payments and Orders Relationship

SELECT COUNT(*) AS unmatched_records
FROM olist_order_payments_dataset p
LEFT JOIN olist_orders_datasets o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;