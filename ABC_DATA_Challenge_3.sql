# Select the ABC_DATA database
USE ABC_DATA;

# Calculate the number of orders and total quantity for each customer
SELECT
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    COUNT(DISTINCT orders.order_id) AS order_count,
    COALESCE(SUM(order_items.quantity), 0) AS total_quantity
FROM customers
LEFT JOIN orders
    ON customers.customer_id = orders.customer_id
LEFT JOIN order_items
    ON orders.order_id = order_items.order_id
GROUP BY
    customers.customer_id,
    customers.first_name,
    customers.last_name;
    
# Find customers whose total spending is greater than 100
SELECT
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    SUM(order_items.quantity * products.price) AS total_spent
FROM customers
JOIN orders
    ON customers.customer_id = orders.customer_id
JOIN order_items
    ON orders.order_id = order_items.order_id
JOIN products
    ON order_items.product_id = products.product_id
GROUP BY
    customers.customer_id,
    customers.first_name,
    customers.last_name
HAVING SUM(order_items.quantity * products.price) > 100;  

# Find products with a total ordered quantity greater than 5
SELECT
    products.product_name,
    SUM(order_items.quantity) AS total_quantity_ordered
FROM products
JOIN order_items
    ON products.product_id = order_items.product_id
GROUP BY
    products.product_id,
    products.product_name
HAVING SUM(order_items.quantity) > 5;  

# Classify products into Budget, Standard, and Premium categories
SELECT
    product_name,
    price,
    CASE
        WHEN price <= 20 THEN 'Budget'
        WHEN price <= 50 THEN 'Standard'
        ELSE 'Premium'
    END AS price_category
FROM products;

# Classify customers according to their total spending
SELECT
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    COALESCE(SUM(order_items.quantity * products.price), 0) AS total_spent,
    CASE
        WHEN COALESCE(SUM(order_items.quantity * products.price), 0) < 50
            THEN 'Low'
        WHEN COALESCE(SUM(order_items.quantity * products.price), 0) < 150
            THEN 'Medium'
        ELSE 'High'
    END AS value_category
FROM customers
LEFT JOIN orders
    ON customers.customer_id = orders.customer_id
LEFT JOIN order_items
    ON orders.order_id = order_items.order_id
LEFT JOIN products
    ON order_items.product_id = products.product_id
GROUP BY
    customers.customer_id,
    customers.first_name,
    customers.last_name;
    
# Display each order with customer information and its total amount
SELECT
    orders.order_id,
    orders.order_date,
    customers.first_name,
    customers.last_name,
    COALESCE(SUM(order_items.quantity * products.price), 0) AS total_amount
FROM orders
INNER JOIN customers
    ON orders.customer_id = customers.customer_id
LEFT JOIN order_items
    ON orders.order_id = order_items.order_id
LEFT JOIN products
    ON order_items.product_id = products.product_id
GROUP BY
    orders.order_id,
    orders.order_date,
    customers.first_name,
    customers.last_name; 
    
# Display order details together with product names and prices
SELECT
    order_items.order_id,
    products.product_name,
    order_items.quantity,
    products.price AS unit_price
FROM order_items
INNER JOIN products
    ON order_items.product_id = products.product_id;  
    
# Display all customers and their orders, including customers without orders
SELECT
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    orders.order_id,
    orders.order_date
FROM customers
LEFT JOIN orders
    ON customers.customer_id = orders.customer_id;    
    
# Identify products that have been sold and products that have never been sold
SELECT
    products.product_name,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM order_items
            WHERE order_items.product_id = products.product_id
        )
        THEN 'Sold'
        ELSE 'Never Sold'
    END AS sold_status
FROM products;    

# Combine customers who have orders with customers who have no orders
SELECT
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    'Has Orders' AS order_status
FROM customers
WHERE EXISTS (
    SELECT 1
    FROM orders
    WHERE orders.customer_id = customers.customer_id
)

UNION

SELECT
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    'No Orders' AS order_status
FROM customers
WHERE NOT EXISTS (
    SELECT 1
    FROM orders
    WHERE orders.customer_id = customers.customer_id
);