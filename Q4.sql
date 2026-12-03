USE ecommerce_analysis;

CREATE TABLE olist_order_reviews_dataset (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date VARCHAR(30),
    review_answer_timestamp VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'C:/Users/admin/Downloads/archive/olist_order_reviews_dataset.csv'
INTO TABLE olist_order_reviews_dataset
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*)
FROM olist_order_reviews_dataset;

select * from olist_order_reviews_dataset limit 5;

SHOW WARNINGS;

#Check Null Values 
SELECT
    COUNT(*) AS total_rows,
    SUM(review_id IS NULL) AS null_review_id,
    SUM(order_id IS NULL) AS null_order_id,
    SUM(review_score IS NULL) AS null_score,
    SUM(review_comment_title IS NULL) AS null_title,
    SUM(review_comment_message IS NULL) AS null_message
FROM olist_order_reviews_dataset;

-- Duplicate Check - Reviews

SELECT
    review_id,
    COUNT(*) AS duplicate_count
FROM olist_order_reviews_dataset
GROUP BY review_id
HAVING COUNT(*) > 1;

-- Inspect repeated review ID

SELECT *
FROM olist_order_reviews_dataset
WHERE review_id = '28642ce6250b94cc72bc85960aec6c62';

-- Check duplicate review and order combinations
SELECT
    review_id,
    order_id,
    COUNT(*) AS duplicate_count
FROM olist_order_reviews_dataset
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

--          Step 3: Incorrect and Inconsistent Values             ---------

-- Check Invalid Review Scores

SELECT *
FROM olist_order_reviews_dataset
WHERE review_score not BETWEEN 1 AND 5;

-- Check extra spaces in Reviews

SELECT *
FROM olist_order_reviews_dataset
WHERE LENGTH(review_id) <> LENGTH(TRIM(review_id))
   or LENGTH(order_id) <> LENGTH(TRIM(order_id))
   or LENGTH(review_comment_title) <> LENGTH(TRIM(review_comment_title))
   or LENGTH(review_comment_message) <> LENGTH(TRIM(review_comment_message));
   
   -- STEP 5: Date Format Validation    ------

-- Check date values in Reviews

SELECT
    review_creation_date,
    review_answer_timestamp
FROM olist_order_reviews_dataset
LIMIT 10;

-- Check invalid dates in Reviews Table

SELECT
    review_id,
    order_id,
    review_creation_date,
    review_answer_timestamp
FROM olist_order_reviews_dataset
WHERE (
    TRIM(review_creation_date) <> ''
    AND STR_TO_DATE(
        TRIM(review_creation_date),
        '%Y-%m-%d %H:%i:%s'
    ) IS NULL
)
OR (
    TRIM(review_answer_timestamp) <> ''
    AND STR_TO_DATE(
        TRIM(review_answer_timestamp),
        '%Y-%m-%d %H:%i:%s'
    ) IS NULL
);
-- Inspect problematic review record

SELECT *
FROM olist_order_reviews_dataset
WHERE review_id = '636b237e87574ba29654deaba9eb9797';

-- Create temporary staging table for Reviews

CREATE TABLE olist_order_reviews_staging (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date VARCHAR(30),
    review_answer_timestamp VARCHAR(30)
);

LOAD DATA LOCAL INFILE
'C:/Users/admin/Downloads/archive/olist_order_reviews_dataset.csv'
INTO TABLE olist_order_reviews_staging
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SHOW WARNINGS;

SELECT *
FROM olist_order_reviews_staging
WHERE review_id = '636b237e87574ba29654deaba9eb9797';

-- Check total rows in staging table

SELECT COUNT(*) AS total_rows
FROM olist_order_reviews_staging;

-- Check invalid dates in Reviews Staging Table

SELECT
    SUM(
        review_creation_date IS NOT NULL
        AND TRIM(review_creation_date) <> ''
        AND STR_TO_DATE(
            TRIM(review_creation_date),
            '%Y-%m-%d %H:%i:%s'
        ) IS NULL
    ) AS invalid_creation_dates,

    SUM(
        review_answer_timestamp IS NOT NULL
        AND TRIM(review_answer_timestamp) <> ''
        AND STR_TO_DATE(
            TRIM(review_answer_timestamp),
            '%Y-%m-%d %H:%i:%s'
        ) IS NULL
    ) AS invalid_answer_dates

FROM olist_order_reviews_staging;

-- Check duplicate Review ID and Order ID combinations

SELECT
    review_id,
    order_id,
    COUNT(*) AS duplicate_count
FROM olist_order_reviews_staging
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

-- Replace old Reviews Table safely

RENAME TABLE
    olist_order_reviews_dataset
        TO olist_order_reviews_backup,
    olist_order_reviews_staging
        TO olist_order_reviews_dataset;
        
SELECT COUNT(*) AS total_rows
FROM olist_order_reviews_dataset;

-- Create new DATETIME columns in Reviews Table

ALTER TABLE olist_order_reviews_dataset
ADD COLUMN review_creation_datetime DATETIME,
ADD COLUMN review_answer_datetime DATETIME;

-- STEP 11: Convert Reviews Dates into DATETIME

SET SQL_SAFE_UPDATES = 0;

UPDATE olist_order_reviews_dataset
SET
    review_creation_datetime =
        STR_TO_DATE(
            NULLIF(TRIM(review_creation_date), ''),
            '%Y-%m-%d %H:%i:%s'
        ),

    review_answer_datetime =
        STR_TO_DATE(
            NULLIF(TRIM(review_answer_timestamp), ''),
            '%Y-%m-%d %H:%i:%s'
        );

SET SQL_SAFE_UPDATES = 1;

-- Verify Reviews Date Conversion

SELECT
    review_creation_date,
    review_creation_datetime,
    review_answer_timestamp,
    review_answer_datetime
FROM olist_order_reviews_dataset
LIMIT 10;

-- Check failed date conversions in Reviews

SELECT
    SUM(
        review_creation_date IS NOT NULL
        AND TRIM(review_creation_date) <> ''
        AND review_creation_datetime IS NULL
    ) AS failed_creation_dates,

    SUM(
        review_answer_timestamp IS NOT NULL
        AND TRIM(review_answer_timestamp) <> ''
        AND review_answer_datetime IS NULL
    ) AS failed_answer_dates

FROM olist_order_reviews_dataset;

-- STEP 13.6: Check Reviews and Orders Relationship

SELECT COUNT(*) AS unmatched_records
FROM olist_order_reviews_dataset r
LEFT JOIN olist_orders_datasets o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;