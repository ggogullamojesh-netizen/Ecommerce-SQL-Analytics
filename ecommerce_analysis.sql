-- E-Commerce Sales & Customer Analytics | PostgreSQL
-- Revenue is discounted line-item value, delivered orders only.

-- ====================================================================
-- 1. Customers by city
-- ====================================================================
SELECT
    city,
    COUNT(*) AS total_customers
FROM customers
GROUP BY city
ORDER BY total_customers DESC;

-- ====================================================================
-- 2. Cities with at least 20 customers
-- ====================================================================
SELECT
    city,
    COUNT(*) AS total_customers
FROM customers
GROUP BY city
HAVING COUNT(*) >= 20
ORDER BY total_customers DESC;

-- ====================================================================
-- 3. Delivered orders by city
-- ====================================================================
SELECT
    c.city,
    COUNT(o.order_id) AS delivered_orders
FROM customers c
JOIN orders o USING(customer_id)
WHERE o.order_status='Delivered'
GROUP BY c.city
ORDER BY delivered_orders DESC;

-- ====================================================================
-- 4. Top five cities by revenue
-- ====================================================================
SELECT
    c.city,
    SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS revenue
FROM customers c
JOIN orders o USING(customer_id)
JOIN order_items i USING(order_id)
WHERE o.order_status='Delivered'
GROUP BY c.city
ORDER BY revenue DESC
LIMIT 5;

-- ====================================================================
-- 5. Top five products by quantity sold
-- ====================================================================
SELECT
    p.product_name,
    SUM(i.quantity) AS quantity_sold,
    SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS revenue
FROM products p
JOIN order_items i USING(product_id)
JOIN orders o USING(order_id)
WHERE o.order_status='Delivered'
GROUP BY p.product_id,
    p.product_name
ORDER BY quantity_sold DESC,
    p.product_id
LIMIT 5;

-- ====================================================================
-- 6. Category performance
-- ====================================================================
SELECT
    p.category,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    SUM(i.quantity) AS quantity_sold,
    SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS revenue
FROM products p
JOIN order_items i USING(product_id)
JOIN orders o USING(order_id)
WHERE o.order_status='Delivered'
GROUP BY p.category
ORDER BY revenue DESC;

-- ====================================================================
-- 7. Monthly revenue
-- ====================================================================
SELECT
    TO_CHAR(o.order_date,'YYYY-MM') AS month,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS revenue
FROM orders o
JOIN order_items i USING(order_id)
WHERE o.order_status='Delivered'
GROUP BY 1
ORDER BY 1;

-- ====================================================================
-- 8. Repeat customers
-- ====================================================================
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS delivered_orders
FROM customers c
JOIN orders o USING(customer_id)
WHERE o.order_status='Delivered'
GROUP BY c.customer_id,
    c.customer_name
HAVING COUNT(o.order_id)>1
ORDER BY delivered_orders DESC;

-- ====================================================================
-- 9. High-value customers
-- ====================================================================
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS total_spent
FROM customers c
JOIN orders o USING(customer_id)
JOIN order_items i USING(order_id)
WHERE o.order_status='Delivered'
GROUP BY c.customer_id,
    c.customer_name
HAVING SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0))>20000
ORDER BY total_spent DESC;

-- ====================================================================
-- 10. Above-average spending among customers with delivered orders
-- ====================================================================
WITH spending AS (
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS total_spent
    FROM customers c
    JOIN orders o USING(customer_id)
    JOIN order_items i USING(order_id)
    WHERE o.order_status='Delivered'
    GROUP BY c.customer_id,
        c.customer_name
),
average_spending AS (
    SELECT
        AVG(total_spent) AS avg_spent
    FROM spending
)
SELECT
    s.*,
    a.avg_spent
FROM spending s
CROSS JOIN average_spending a
WHERE s.total_spent>a.avg_spent
ORDER BY s.total_spent DESC;

-- ====================================================================
-- 11. Top three products by revenue per category
-- ====================================================================
WITH product_revenue AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS revenue
    FROM products p
    JOIN order_items i USING(product_id)
    JOIN orders o USING(order_id)
    WHERE o.order_status='Delivered'
    GROUP BY p.product_id,
        p.product_name,
        p.category
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER(PARTITION BY category ORDER BY revenue DESC,product_id) AS product_rank
    FROM product_revenue
)
SELECT
    *
FROM ranked
WHERE product_rank<=3
ORDER BY category,
    product_rank;

-- ====================================================================
-- 12. Month-over-month revenue growth (assumes consecutive months)
-- ====================================================================
WITH monthly AS (
    SELECT
        TO_CHAR(o.order_date,'YYYY-MM') AS month,
        SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS revenue
    FROM orders o
    JOIN order_items i USING(order_id)
    WHERE o.order_status='Delivered'
    GROUP BY 1
),
previous AS (
    SELECT
        *,
        LAG(revenue) OVER(ORDER BY month) AS previous_revenue
    FROM monthly
)
SELECT
    *,
    ROUND((revenue-previous_revenue)*100/NULLIF(previous_revenue,0),2) AS growth_pct
FROM previous
ORDER BY month;

-- ====================================================================
-- 13. Customer segmentation (customers with delivered orders)
-- ====================================================================
WITH spending AS (
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS total_spent
    FROM customers c
    JOIN orders o USING(customer_id)
    JOIN order_items i USING(order_id)
    WHERE o.order_status='Delivered'
    GROUP BY c.customer_id,
        c.customer_name
)
SELECT
    *,
    CASE WHEN total_spent>=50000 THEN 'Premium' WHEN total_spent>=20000 THEN 'Regular' ELSE 'Budget' END AS customer_segment
FROM spending;

-- ====================================================================
-- 14. Payment method performance (one payment per order)
-- ====================================================================
SELECT
    p.payment_method,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0)) AS revenue,
    ROUND(SUM(i.quantity*i.unit_price*(1-i.discount_pct/100.0))/COUNT(DISTINCT o.order_id),2) AS average_order_value
FROM payments p
JOIN orders o USING(order_id)
JOIN order_items i USING(order_id)
WHERE o.order_status='Delivered'
GROUP BY p.payment_method
ORDER BY revenue DESC;

-- ====================================================================
-- 15. Delivery performance: order to delivery in days
-- ====================================================================
SELECT
    c.city,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(d.delivered_date-o.order_date),2) AS avg_delivery_days,
    MIN(d.delivered_date-o.order_date) AS min_delivery_days,
    MAX(d.delivered_date-o.order_date) AS max_delivery_days
FROM customers c
JOIN orders o USING(customer_id)
JOIN deliveries d USING(order_id)
WHERE o.order_status='Delivered' AND d.delivered_date IS NOT NULL
GROUP BY c.city
ORDER BY avg_delivery_days DESC;

-- ====================================================================
-- 16. Cancellation rate by city (all orders in denominator)
-- ====================================================================
SELECT
    c.city,
    COUNT(o.order_id) AS total_orders,
    COUNT(CASE WHEN o.order_status='Cancelled' THEN 1 END) AS cancelled_orders,
    ROUND(COUNT(CASE WHEN o.order_status='Cancelled' THEN 1 END)*100.0/COUNT(o.order_id),2) AS cancellation_rate_pct
FROM customers c
JOIN orders o USING(customer_id)
GROUP BY c.city
ORDER BY cancellation_rate_pct DESC;
