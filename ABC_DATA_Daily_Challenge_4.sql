# ABC_DATA Daily Challenge 4
# Nested Queries, CTEs and Window Functions

# Select the ABC_DATA database

USE ABC_DATA;

# Question 1: Find orders above each customer's average order value

SELECT
    order_totals.order_id,
    order_totals.customer_id,
    order_totals.order_total

FROM (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.quantity * p.price) AS order_total

    FROM orders AS o

    JOIN order_items AS oi
        ON o.order_id = oi.order_id

    JOIN products AS p
        ON oi.product_id = p.product_id

    GROUP BY o.order_id, o.customer_id
) AS order_totals

WHERE order_totals.order_total > (

    SELECT AVG(customer_orders.order_total)

    FROM (
        SELECT
            o2.order_id,
            o2.customer_id,
            SUM(oi2.quantity * p2.price) AS order_total

        FROM orders AS o2

        JOIN order_items AS oi2
            ON o2.order_id = oi2.order_id

        JOIN products AS p2
            ON oi2.product_id = p2.product_id

        GROUP BY o2.order_id, o2.customer_id
    ) AS customer_orders

    WHERE customer_orders.customer_id = order_totals.customer_id
);

# Question 2: Find products priced above the average product price

SELECT
    product_name,
    price

FROM products

WHERE price > (
    SELECT AVG(price)
    FROM products
);

# Question 3: Find customers whose spending is above the average customer spending

SELECT
    customer_totals.customer_name,
    customer_totals.total_spent

FROM (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,

        COALESCE(
            SUM(oi.quantity * p.price),
            0
        ) AS total_spent

    FROM customers AS c

    LEFT JOIN orders AS o
        ON c.customer_id = o.customer_id

    LEFT JOIN order_items AS oi
        ON o.order_id = oi.order_id

    LEFT JOIN products AS p
        ON oi.product_id = p.product_id

    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
) AS customer_totals

WHERE customer_totals.total_spent > (

    SELECT AVG(all_customers.total_spent)

    FROM (
        SELECT
            c.customer_id,

            COALESCE(
                SUM(oi.quantity * p.price),
                0
            ) AS total_spent

        FROM customers AS c

        LEFT JOIN orders AS o
            ON c.customer_id = o.customer_id

        LEFT JOIN order_items AS oi
            ON o.order_id = oi.order_id

        LEFT JOIN products AS p
            ON oi.product_id = p.product_id

        GROUP BY c.customer_id
    ) AS all_customers
);

# Question 4: Calculate revenue per product using a CTE

WITH product_revenue AS (

    SELECT
        p.product_name,
        SUM(oi.quantity * p.price) AS total_revenue

    FROM products AS p

    JOIN order_items AS oi
        ON p.product_id = oi.product_id

    GROUP BY p.product_id, p.product_name
)

SELECT
    product_name,
    total_revenue

FROM product_revenue

WHERE total_revenue > 200;

SELECT
    product_name,
    total_revenue
FROM product_revenue
WHERE total_revenue > 200;

# Question 5: Find customers whose order count is above average using a CTE

WITH customer_orders AS (

    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        COUNT(o.order_id) AS order_count

    FROM customers AS c

    LEFT JOIN orders AS o
        ON c.customer_id = o.customer_id

    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)

SELECT
    customer_name,
    order_count

FROM customer_orders

WHERE order_count > (
    SELECT AVG(order_count)
    FROM customer_orders
);

# Question 6: Calculate daily revenue using a CTE

WITH daily_revenue AS (

    SELECT
        DATE(o.order_date) AS order_date,
        SUM(oi.quantity * p.price) AS daily_revenue

    FROM orders AS o

    JOIN order_items AS oi
        ON o.order_id = oi.order_id

    JOIN products AS p
        ON oi.product_id = p.product_id

    GROUP BY DATE(o.order_date)
)

SELECT
    order_date,
    daily_revenue

FROM daily_revenue

ORDER BY daily_revenue DESC;

# Question 7: Rank customers according to their total spending

WITH customer_spending AS (

    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,

        COALESCE(
            SUM(oi.quantity * p.price),
            0
        ) AS total_spent

    FROM customers AS c

    LEFT JOIN orders AS o
        ON c.customer_id = o.customer_id

    LEFT JOIN order_items AS oi
        ON o.order_id = oi.order_id

    LEFT JOIN products AS p
        ON oi.product_id = p.product_id

    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)

SELECT
    customer_name,
    total_spent,

    RANK() OVER (
        ORDER BY total_spent DESC
    ) AS spending_rank

FROM customer_spending;

# Question 8: Number each customer's orders in chronological order

SELECT
    customer_id,
    order_id,
    order_date,

    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
    ) AS order_number

FROM orders;

# Question 9: Calculate running total revenue using a window function

WITH daily_revenue AS (

    SELECT
        DATE(o.order_date) AS order_date,
        SUM(oi.quantity * p.price) AS daily_revenue

    FROM orders AS o

    JOIN order_items AS oi
        ON o.order_id = oi.order_id

    JOIN products AS p
        ON oi.product_id = p.product_id

    GROUP BY DATE(o.order_date)
)

SELECT
    order_date,
    daily_revenue,

    SUM(daily_revenue) OVER (
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_revenue

FROM daily_revenue

ORDER BY order_date;

# Bonus Challenge: Create a customer summary and rank customers by spending

WITH customer_summary AS (

    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,

        COUNT(DISTINCT o.order_id) AS total_orders,

        COALESCE(SUM(oi.quantity), 0) AS total_items,

        COALESCE(
            SUM(oi.quantity * p.price),
            0
        ) AS total_spent

    FROM customers AS c

    LEFT JOIN orders AS o
        ON c.customer_id = o.customer_id

    LEFT JOIN order_items AS oi
        ON o.order_id = oi.order_id

    LEFT JOIN products AS p
        ON oi.product_id = p.product_id

    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)

SELECT
    customer_name,
    total_orders,
    total_items,
    total_spent,

    RANK() OVER (
        ORDER BY total_spent DESC
    ) AS spending_rank

FROM customer_summary;