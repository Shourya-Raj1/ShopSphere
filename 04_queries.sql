-- Query 1: Customer order and payment details

SELECT 
    o.order_id,
    c.full_name AS customer_name,
    o.order_date,
    o.total_amount,
    o.discount_amount,
    p.amount AS payment_amount,
    p.payment_method,
    p.payment_status,
    o.order_status
FROM
    orders o
        INNER JOIN
    customers c ON o.customer_id = c.customer_id
        INNER JOIN
    payments p ON o.order_id = p.order_id
ORDER BY o.order_id;

-- Query 2: Seller-wise product count

SELECT
    s.seller_id,
    s.seller_name,
    COUNT(p.product_id) AS total_products,
    COALESCE(SUM(p.stock_quantity), 0)
        AS total_stock
FROM sellers s
LEFT JOIN products p
    ON s.seller_id = p.seller_id
GROUP BY s.seller_id, s.seller_name
ORDER BY total_products DESC;

-- Query 3: Parent category and subcategory hierarchy

SELECT
    child.category_name AS subcategory,
    parent.category_name AS parent_category
FROM categories child
INNER JOIN categories parent
    ON child.parent_category_id =
       parent.category_id
ORDER BY parent.category_name;

-- Query 4: High-value customers

SELECT
    c.customer_id,
    c.full_name,
    COUNT(o.order_id) AS paid_orders,
    SUM(p.amount) AS gross_amount_paid
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN payments p
    ON o.order_id = p.order_id
WHERE p.payment_status = 'Success'
GROUP BY c.customer_id, c.full_name
HAVING SUM(p.amount) > 10000
ORDER BY gross_amount_paid DESC;

-- Query 5: Categories with inventory value above 50000

SELECT
    c.category_name,
    COUNT(p.product_id) AS total_products,
    SUM(p.stock_quantity) AS total_units,
    SUM(p.price * p.stock_quantity)
        AS inventory_value
FROM categories c
JOIN products p
    ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING SUM(p.price * p.stock_quantity) > 50000
ORDER BY inventory_value DESC;

-- Query 6: Above-average priced products

SELECT
    product_id,
    product_name,
    price
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
)
ORDER BY price DESC;

-- Query 7: Correlated subquery for premium products

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price
FROM products p
JOIN categories c
    ON p.category_id = c.category_id
WHERE p.price > (
    SELECT AVG(p2.price)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY c.category_name, p.price DESC;

-- Query 8: Product stock classification

SELECT
    product_id,
    product_name,
    stock_quantity,
    reorder_level,
    CASE
        WHEN stock_quantity = 0
            THEN 'Out of Stock'
        WHEN stock_quantity < reorder_level
            THEN 'Low Stock'
        WHEN stock_quantity = reorder_level
            THEN 'Reorder Threshold'
        ELSE 'Available'
    END AS stock_status
FROM products
ORDER BY stock_quantity ASC;

-- Query 9: Customer segmentation by purchase value

SELECT
    c.customer_id,
    c.full_name,
    COALESCE(SUM(p.amount), 0) AS total_spent,
    CASE
        WHEN COALESCE(SUM(p.amount), 0) >= 50000
            THEN 'Platinum'
        WHEN COALESCE(SUM(p.amount), 0) >= 20000
            THEN 'Gold'
        WHEN COALESCE(SUM(p.amount), 0) >= 5000
            THEN 'Silver'
        ELSE 'Regular'
    END AS customer_segment
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
LEFT JOIN payments p
    ON o.order_id = p.order_id
    AND p.payment_status = 'Success'
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC;

-- Query 10: Monthly gross payment collection

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m')
        AS sales_month,
    COUNT(DISTINCT o.order_id) AS paid_orders,
    SUM(p.amount) AS gross_sales
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
WHERE p.payment_status IN ('Success', 'Refunded')
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- Query 11: Courier delivery performance

SELECT
    courier_name,
    COUNT(*) AS delivered_shipments,
    ROUND(
        AVG(DATEDIFF(delivery_date, shipped_date)),
        2
    ) AS average_delivery_days
FROM shipments
WHERE shipment_status = 'Delivered'
AND delivery_date IS NOT NULL
AND shipped_date IS NOT NULL
GROUP BY courier_name
ORDER BY average_delivery_days;

-- Query 12: Category-wise product price ranking

SELECT
    c.category_name,
    p.product_name,
    p.price,
    RANK() OVER (
        PARTITION BY p.category_id
        ORDER BY p.price DESC
    ) AS price_rank
FROM products p
JOIN categories c
    ON p.category_id = c.category_id
ORDER BY c.category_name, price_rank;

-- Query 13: Latest order using ROW_NUMBER

WITH ranked_orders AS (
    SELECT
        o.order_id,
        o.customer_id,
        c.full_name,
        o.order_date,
        o.order_status,
        ROW_NUMBER() OVER (
            PARTITION BY o.customer_id
            ORDER BY o.order_date DESC,
                     o.order_id DESC
        ) AS row_num
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
)
SELECT
    customer_id,
    full_name,
    order_id,
    order_date,
    order_status
FROM ranked_orders
WHERE row_num = 1;

-- Query 14: Cumulative daily payment collection

WITH daily_sales AS (
    SELECT
        DATE(payment_date) AS sales_date,
        SUM(amount) AS daily_revenue
    FROM payments
    WHERE payment_status IN ('Success', 'Refunded')
    GROUP BY DATE(payment_date)
)
SELECT
    sales_date,
    daily_revenue,
    SUM(daily_revenue) OVER (
        ORDER BY sales_date
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS cumulative_revenue
FROM daily_sales
ORDER BY sales_date;

-- Query 15: KPI - Top 10 products by net revenue

WITH item_refunds AS (
    SELECT
        order_id,
        item_no,
        SUM(refund_amount) AS refunded_amount
    FROM returns
    WHERE return_status = 'Completed'
    GROUP BY order_id, item_no
)
SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS units_sold,
    ROUND(
        SUM(
            oi.subtotal *
            (1 - o.discount_amount /
                 NULLIF(o.total_amount, 0))
            - COALESCE(r.refunded_amount, 0)
        ), 2
    ) AS net_revenue
FROM products p
JOIN order_items oi
    ON p.product_id = oi.product_id
JOIN orders o
    ON oi.order_id = o.order_id
JOIN payments pay
    ON o.order_id = pay.order_id
LEFT JOIN item_refunds r
    ON oi.order_id = r.order_id
    AND oi.item_no = r.item_no
WHERE pay.payment_status IN ('Success', 'Refunded')
AND o.order_status <> 'Cancelled'
GROUP BY p.product_id, p.product_name
ORDER BY net_revenue DESC
LIMIT 10;

-- Query 16: KPI - Historical customer lifetime value

WITH order_refunds AS (
    SELECT
        order_id,
        SUM(refund_amount) AS total_refund
    FROM returns
    WHERE return_status = 'Completed'
    GROUP BY order_id
)
SELECT
    c.customer_id,
    c.full_name,
    COUNT(p.payment_id) AS paid_orders,
    ROUND(
        COALESCE(SUM(p.amount), 0)
        - COALESCE(SUM(
            CASE
                WHEN p.payment_id IS NOT NULL
                THEN r.total_refund
                ELSE 0
            END
        ), 0),
        2
    ) AS customer_lifetime_value
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
    AND o.order_status <> 'Cancelled'
LEFT JOIN payments p
    ON o.order_id = p.order_id
    AND p.payment_status IN ('Success', 'Refunded')
LEFT JOIN order_refunds r
    ON o.order_id = r.order_id
GROUP BY c.customer_id, c.full_name
ORDER BY customer_lifetime_value DESC;

-- Query 17: KPI - Repeat-purchase rate

WITH customer_purchases AS (
    SELECT
        o.customer_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM orders o
    JOIN payments p
        ON o.order_id = p.order_id
    WHERE p.payment_status IN ('Success', 'Refunded')
    AND o.order_status <> 'Cancelled'
    GROUP BY o.customer_id
)
SELECT
    COUNT(*) AS purchasing_customers,
    COUNT(
        CASE WHEN order_count > 1 THEN 1 END
    ) AS repeat_customers,
    ROUND(
        COUNT(
            CASE WHEN order_count > 1 THEN 1 END
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_purchase_rate
FROM customer_purchases;

-- Query 18: KPI - Category-wise completed return rate

WITH sold_units AS (
    SELECT
        p.category_id,
        SUM(oi.quantity) AS total_units_sold
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY p.category_id
),
returned_units AS (
    SELECT
        p.category_id,
        SUM(r.return_quantity) AS total_returned
    FROM returns r
    JOIN order_items oi
        ON r.order_id = oi.order_id
        AND r.item_no = oi.item_no
    JOIN products p
        ON oi.product_id = p.product_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE r.return_status = 'Completed'
    AND o.order_status = 'Delivered'
    GROUP BY p.category_id
)
SELECT
    c.category_name,
    s.total_units_sold,
    COALESCE(r.total_returned, 0)
        AS returned_units,
    ROUND(
        COALESCE(r.total_returned, 0) * 100.0
        / NULLIF(s.total_units_sold, 0),
        2
    ) AS return_rate_percent
FROM sold_units s
JOIN categories c
    ON s.category_id = c.category_id
LEFT JOIN returned_units r
    ON s.category_id = r.category_id
ORDER BY return_rate_percent DESC;

-- Query 19: KPI - Month-on-month gross sales growth

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(payment_date, '%Y-%m')
            AS sales_month,
        SUM(amount) AS current_sales
    FROM payments
    WHERE payment_status IN ('Success', 'Refunded')
    GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
),
sales_comparison AS (
    SELECT
        sales_month,
        current_sales,
        LAG(current_sales) OVER (
            ORDER BY sales_month
        ) AS previous_sales
    FROM monthly_sales
)
SELECT
    sales_month,
    current_sales,
    previous_sales,
    ROUND(
        (current_sales - previous_sales)
        * 100.0 /
        NULLIF(previous_sales, 0),
        2
    ) AS growth_percentage
FROM sales_comparison
ORDER BY sales_month;

-- Query 20: Validate order totals and payments

WITH item_totals AS (
    SELECT
        order_id,
        SUM(subtotal) AS calculated_total
    FROM order_items
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.total_amount AS recorded_total,
    COALESCE(i.calculated_total, 0)
        AS calculated_total,
    o.total_amount - o.discount_amount
        AS payable_amount,
    p.amount AS payment_amount,
    CASE
        WHEN i.order_id IS NULL
            THEN 'Missing order items'
        WHEN p.payment_id IS NULL
            THEN 'Missing payment'
        WHEN o.total_amount <> i.calculated_total
            THEN 'Order total mismatch'
        WHEN p.amount <>
             o.total_amount - o.discount_amount
            THEN 'Payment amount mismatch'
        ELSE 'Consistent'
    END AS validation_status
FROM orders o
LEFT JOIN item_totals i
    ON o.order_id = i.order_id
LEFT JOIN payments p
    ON o.order_id = p.order_id
ORDER BY o.order_id;

SELECT * FROM vw_manager_dashboard;