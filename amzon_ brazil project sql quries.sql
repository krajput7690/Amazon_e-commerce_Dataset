-- ==================================================================
-- SQL E-commerce Data Analysis Project
-- Name: Karan Singh Sirohiya
-- Tools Used: MySQL
-- Dataset: amazon Brazilian  Dataset
-- ==================================================================

-- ==================================================================
-- Question 1
-- Find the total number of orders fulfilled by each seller state.
-- ==================================================================

SELECT
    seller_state,
    COUNT(DISTINCT order_id) AS total_orders
FROM sellers
JOIN order_items USING(seller_id)
GROUP BY seller_state
ORDER BY total_orders DESC;


-- =========================================================================================================
-- Question 2
-- For each product category, calculate the cumulative revenue generated as orders come in over time.
-- =========================================================================================================

SELECT
    product_category_name,
    DATE(order_purchase_timestamp) AS order_date,
    SUM(price) AS daily_revenue,
    SUM(SUM(price)) OVER(
        PARTITION BY product_category_name
        ORDER BY DATE(order_purchase_timestamp)
    ) AS cumulative_revenue
FROM orders
JOIN order_items USING(order_id)
JOIN products USING(product_id)
WHERE product_category_name IS NOT NULL
GROUP BY
    product_category_name,
    DATE(order_purchase_timestamp)
ORDER BY
    product_category_name,
    order_date;


-- ============================================================================================================
-- Question 3
-- Which payment method do customers use the most, and what is the average order value for each payment type?
-- ============================================================================================================

SELECT
    payment_type,
    COUNT(order_id) AS total_orders,
    ROUND(AVG(payment_value),2) AS average_order_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_orders DESC;

-- =============================================================================================
-- Question 4
-- Find the customer who has spent the most money across all their orders.
-- =============================================================================================

SELECT
    customer_unique_id,
    SUM(payment_value) AS total_spent
FROM customers
JOIN orders USING(customer_id)
JOIN order_payments USING(order_id)
GROUP BY customer_unique_id
ORDER BY total_spent DESC
LIMIT 1;


-- ============================================================================
-- Question 5
-- Find the average review score for each product category.
-- ===========================================================================

SELECT
    product_category_name,
    ROUND(AVG(review_score), 2) AS average_review_score
FROM products
JOIN order_items USING(product_id)
JOIN order_reviews USING(order_id)
WHERE product_category_name IS NOT NULL
GROUP BY product_category_name
ORDER BY average_review_score DESC;


-- =====================================================
-- Question 6
-- Find the total number of orders placed by each customer,
-- broken down by the state they live in.
-- =====================================================

SELECT
    customer_state,
    customer_unique_id,
    COUNT(order_id) AS total_orders
FROM customers
JOIN orders USING(customer_id)
GROUP BY
    customer_state,
    customer_unique_id
ORDER BY
    customer_state,
    total_orders DESC;


-- =====================================================
-- Question 7
-- Identify sellers who registered on the platform
-- but have never fulfilled a single order.
-- =====================================================

SELECT
    seller_id,
    seller_city,
    seller_state
FROM sellers
LEFT JOIN order_items USING(seller_id)
WHERE order_id IS NULL;


-- =====================================================
-- Question 8
-- Find the top 5 product categories by total revenue.
-- =====================================================

SELECT
    product_category_name,
    SUM(price) AS total_revenue
FROM products
JOIN order_items USING(product_id)
WHERE product_category_name IS NOT NULL
GROUP BY product_category_name
ORDER BY total_revenue DESC
LIMIT 5;


-- =====================================================
-- Question 9
-- Find the median delivery time (in days)
-- between order placement and actual delivery.
-- =====================================================

WITH delivery_time AS
(
    SELECT
        DATEDIFF(order_delivered_customer_date,
                 order_purchase_timestamp) AS delivery_days
    FROM orders
    WHERE order_delivered_customer_date IS NOT NULL
),

ranked AS
(
    SELECT
        delivery_days,
        ROW_NUMBER() OVER(ORDER BY delivery_days) AS row_num,
        COUNT(*) OVER() AS total_rows
    FROM delivery_time
)

SELECT
    AVG(delivery_days) AS median_delivery_time
FROM ranked
WHERE row_num IN
(
    FLOOR((total_rows + 1) / 2),
    FLOOR((total_rows + 2) / 2)
);


-- =====================================================
-- Question 10
-- Find all products that have never been ordered.
-- =====================================================

SELECT
    product_id,
    product_category_name
FROM products
LEFT JOIN order_items USING(product_id)
WHERE order_id IS NULL;


-- =====================================================
-- Question 11
-- Find sellers who have fulfilled more orders
-- than the average seller on the platform.
-- =====================================================

SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders
FROM order_items
GROUP BY seller_id
HAVING COUNT(DISTINCT order_id) >
(
    SELECT AVG(total_orders)
    FROM
    (
        SELECT
            COUNT(DISTINCT order_id) AS total_orders
        FROM order_items
        GROUP BY seller_id
    ) AS average_orders
)
ORDER BY total_orders DESC;



-- =====================================================
-- Question 12
-- Find which Brazilian states have the highest average
-- customer review score for orders delivered there.
-- =====================================================

SELECT
    customer_state,
    ROUND(AVG(review_score), 2) AS average_review_score
FROM customers
JOIN orders USING(customer_id)
JOIN order_reviews USING(order_id)
WHERE order_status = 'delivered'
GROUP BY customer_state
ORDER BY average_review_score DESC;


-- =====================================================
-- Question 13
-- Identify customers who have placed orders
-- but never left a review.
-- =====================================================

SELECT
    customer_unique_id,
    order_id
FROM customers
JOIN orders USING(customer_id)
LEFT JOIN order_reviews USING(order_id)
WHERE review_id IS NULL;


-- =====================================================
-- Question 14
-- Identify monthly order trends and highlight
-- the peak sales month across the platform.
-- =====================================================

SELECT
    YEAR(order_purchase_timestamp) AS order_year,
    MONTHNAME(order_purchase_timestamp) AS order_month,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY
    YEAR(order_purchase_timestamp),
    MONTH(order_purchase_timestamp),
    MONTHNAME(order_purchase_timestamp)
ORDER BY
    total_orders DESC;
