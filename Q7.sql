--                 Exploratory Data Analysis (EDA)            ----

# Question: What are the total delivered orders and total product sales?
-- EDA STEP 1: Overall Sales Performance

SELECT
    COUNT(DISTINCT o.order_id) AS total_delivered_orders,

    COUNT(*) AS total_order_items,

    ROUND(SUM(oi.price), 2) AS total_product_sales,

    ROUND(SUM(oi.freight_value), 2) AS total_freight_value,

    ROUND(SUM(oi.price + oi.freight_value), 2)
        AS total_sales_including_freight

FROM olist_orders_datasets o

INNER JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered';

# Which month has the highest sales?
-- EDA STEP 2: Monthly Sales Analysis
-- Find monthly sales performance

SELECT
    DATE_FORMAT(
        o.order_purchase_datetime,
        '%Y-%m'
    ) AS order_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS total_product_sales,

    ROUND(SUM(oi.freight_value), 2) AS total_freight,

    ROUND(SUM(oi.price + oi.freight_value), 2)
        AS total_sales

FROM olist_orders_datasets o

INNER JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY DATE_FORMAT(o.order_purchase_datetime, '%Y-%m')

ORDER BY total_product_sales DESC;


# Which product category generates the highest sales?
-- EDA STEP 3: Product Category Sales Analysis
-- Find top 10 product categories by sales

SELECT
    p.product_category_name,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(*) AS total_items,

    ROUND(SUM(oi.price), 2) AS total_sales

FROM olist_orders_datasets o

INNER JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id

INNER JOIN olist_products_dataset p
    ON oi.product_id = p.product_id

WHERE o.order_status = 'delivered'

GROUP BY p.product_category_name

ORDER BY total_sales DESC

LIMIT 10;

# Which payment method is most commonly used by customers, and 
#which payment method generates the highest payment value?

-- EDA STEP 4: Payment Method Analysis
-- Analyze payment methods used in delivered orders

SELECT
    p.payment_type,

    COUNT(DISTINCT p.order_id) AS total_orders,

    COUNT(*) AS total_payment_records,

    ROUND(SUM(p.payment_value), 2)
        AS total_payment_value

FROM olist_order_payments_dataset p

INNER JOIN olist_orders_datasets o
    ON p.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY p.payment_type

ORDER BY total_payment_value DESC;

# Which states have the highest number of customers?

-- EDA STEP 5: Customer State Analysis
-- Find states with the highest number of customers

SELECT
    c.customer_state,

    COUNT(DISTINCT c.customer_unique_id) AS total_customers,

    COUNT(DISTINCT o.order_id) AS total_orders

FROM olist_customers_dataset c

INNER JOIN olist_orders_datasets o
    ON c.customer_id = o.customer_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state

ORDER BY total_customers DESC

LIMIT 10;

# How many customers made repeat purchases?

-- EDA STEP 6: Repeat Customer Analysis
-- Find customers who made multiple purchases

SELECT
    c.customer_unique_id,

    COUNT(DISTINCT o.order_id) AS total_orders

FROM olist_customers_dataset c

INNER JOIN olist_orders_datasets o
    ON c.customer_id = o.customer_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_unique_id

HAVING COUNT(DISTINCT o.order_id) > 1

ORDER BY total_orders DESC;

# What is the total number of repeat customers, and 
# what percentage of customers made repeat purchases?

-- EDA STEP 6.1: Repeat Customer Summary

SELECT
    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN total_orders > 1 THEN 1
        ELSE 0
    END) AS repeat_customers,

    SUM(CASE
        WHEN total_orders = 1 THEN 1
        ELSE 0
    END) AS one_time_customers,

    ROUND(
        SUM(CASE
            WHEN total_orders > 1 THEN 1
            ELSE 0
        END) * 100 / COUNT(*),
        2
    ) AS repeat_customer_percentage

FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders

    FROM olist_customers_dataset c

    INNER JOIN olist_orders_datasets o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
) AS customer_summary;

-- EDA STEP 7: Delivery Performance Analysis

SELECT
    COUNT(*) AS total_delivered_orders,

    SUM(
        CASE
            WHEN order_delivered_customer_datetime
                 <= order_estimated_delivery_datetime
            THEN 1 ELSE 0
        END
    ) AS on_time_orders,

    SUM(
        CASE
            WHEN order_delivered_customer_datetime
                 > order_estimated_delivery_datetime
            THEN 1 ELSE 0
        END
    ) AS late_orders

FROM olist_orders_datasets
WHERE order_status = 'delivered';

-- EDA STEP 7.2: Average Delivery Delay

SELECT
    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_datetime,
                order_estimated_delivery_datetime
            )
        ), 2
    ) AS average_delay_days

FROM olist_orders_datasets
WHERE order_status = 'delivered'
AND order_delivered_customer_datetime
    > order_estimated_delivery_datetime;
    
    -- EDA STEP 8: Review Score Distribution

SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM olist_order_reviews_dataset
GROUP BY review_score
ORDER BY review_score;

-- EDA STEP 8.2: Average Review Score

SELECT
    ROUND(AVG(review_score), 2) AS average_review_score
FROM olist_order_reviews_dataset;

-- EDA STEP 8.3: Positive vs Low Reviews

SELECT
    CASE
        WHEN review_score IN (4, 5) THEN 'Positive Reviews'
        WHEN review_score IN (1, 2) THEN 'Low Reviews'
        ELSE 'Neutral Reviews'
    END AS review_category,

    COUNT(*) AS total_reviews

FROM olist_order_reviews_dataset
GROUP BY review_category
ORDER BY total_reviews DESC;

-- EDA STEP 9.1: Top 10 Sellers by Delivered Orders

SELECT
    oi.seller_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(oi.price), 2) AS total_product_sales

FROM olist_order_items_dataset oi

INNER JOIN olist_orders_datasets o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY oi.seller_id
ORDER BY total_orders DESC
LIMIT 10;

-- EDA STEP 9.2: Top 10 Sellers by Product Sales

SELECT
    oi.seller_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(oi.price), 2) AS total_product_sales

FROM olist_order_items_dataset oi

INNER JOIN olist_orders_datasets o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY oi.seller_id
ORDER BY total_product_sales DESC
LIMIT 10;

-- EDA STEP 9.3: Average Order Value by Seller

SELECT
    oi.seller_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_product_sales,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id), 2
    ) AS average_sales_per_order

FROM olist_order_items_dataset oi

INNER JOIN olist_orders_datasets o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY oi.seller_id
HAVING COUNT(DISTINCT o.order_id) >= 100

ORDER BY average_sales_per_order DESC
LIMIT 10;

-- EDA STEP 10.1: Top 10 Products by Quantity Sold

SELECT
    product_id,
    COUNT(*) AS total_quantity_sold,
    ROUND(SUM(price), 2) AS total_product_sales

FROM olist_order_items_dataset

GROUP BY product_id
ORDER BY total_quantity_sold DESC
LIMIT 10;

-- EDA STEP 10.2: Top 10 Products by Sales Value

SELECT
    product_id,
    COUNT(*) AS total_quantity_sold,
    ROUND(SUM(price), 2) AS total_product_sales

FROM olist_order_items_dataset

GROUP BY product_id
ORDER BY total_product_sales DESC
LIMIT 10;

-- EDA STEP 10.3: Product Category by Quantity Sold

SELECT
    p.product_category_name,
    COUNT(*) AS total_quantity_sold,
    ROUND(SUM(oi.price), 2) AS total_product_sales

FROM olist_order_items_dataset oi

INNER JOIN olist_products_dataset p
    ON oi.product_id = p.product_id

GROUP BY p.product_category_name
ORDER BY total_quantity_sold DESC
LIMIT 10;

-- EDA STEP 10.4: Average Product Price by Category

SELECT
    p.product_category_name,
    COUNT(*) AS total_items_sold,
    ROUND(AVG(oi.price), 2) AS average_product_price

FROM olist_order_items_dataset oi

INNER JOIN olist_products_dataset p
    ON oi.product_id = p.product_id

GROUP BY p.product_category_name
ORDER BY average_product_price DESC
LIMIT 10;


-- EDA STEP 11.1: Orders per Customer

SELECT
    total_orders,
    COUNT(*) AS total_customers

FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders

    FROM olist_customers_dataset c

    INNER JOIN olist_orders_datasets o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
) AS customer_orders

GROUP BY total_orders
ORDER BY total_orders;

-- EDA STEP 11.2: Average Orders per Customer

SELECT
    COUNT(*) AS total_customers,
    ROUND(AVG(total_orders), 2) AS average_orders_per_customer,
    MAX(total_orders) AS maximum_orders_by_customer

FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders

    FROM olist_customers_dataset c

    INNER JOIN olist_orders_datasets o
        ON c.customer_id = o.customer_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
) AS customer_orders;

-- EDA STEP 11.3: Monthly Unique Customer Analysis

SELECT
    DATE_FORMAT(o.order_purchase_datetime, '%Y-%m') AS order_month,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    COUNT(DISTINCT o.order_id) AS total_orders

FROM olist_orders_datasets o

INNER JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'

GROUP BY order_month
ORDER BY order_month;

-- EDA STEP 12.1: Freight vs Product Sales

SELECT
    ROUND(SUM(price), 2) AS total_product_sales,
    ROUND(SUM(freight_value), 2) AS total_freight_value,

    ROUND(
        SUM(freight_value) / SUM(price) * 100, 2
    ) AS freight_percentage

FROM olist_order_items_dataset;

-- EDA STEP 12.2: Average Freight per Order

SELECT
    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(freight_value), 2) AS total_freight,

    ROUND(
        SUM(freight_value) / COUNT(DISTINCT order_id), 2
    ) AS average_freight_per_order

FROM olist_order_items_dataset;