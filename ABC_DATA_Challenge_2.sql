# Select the ABC_DATA database to work with
USE ABC_DATA;

SELECT * FROM customers;

# Find customers who registered within the last 30 days
SELECT
    customer_id,
    first_name,
    last_name,
    email,
    registration_date
FROM customers
WHERE registration_date >= DATE_SUB(CURRENT_TIMESTAMP, INTERVAL 30 DAY);

# Find products costing more than 50, from highest to lowest price
SELECT
    product_name,
    price
FROM products
WHERE price > 50
ORDER BY price DESC;

# Find products with fewer than 5 units in stock
SELECT
    product_name,
    stock
FROM products
WHERE stock < 5;

# Display the five most expensive products
SELECT
    product_name,
    price
FROM products
ORDER BY price DESC
LIMIT 5;

# Display the five most recent orders
SELECT
    order_id,
    customer_id,
    order_date
FROM orders
ORDER BY order_date DESC, order_id DESC
LIMIT 5;

# Check the current stock of Gaming Chair
SELECT product_id, product_name, stock
FROM products
WHERE product_id = 1;

# Increase Gaming Chair stock by 10 units
UPDATE products
SET stock = stock + 10
WHERE product_id = 1;

# Check whether product 10 is used in any order items
SELECT *
FROM order_items
WHERE product_id = 10;

# Delete Noise Cancelling Earbuds from the products table
DELETE FROM products
WHERE product_id = 10;

# Check that product 10 has been deleted
SELECT *
FROM products
WHERE product_id = 10;

# Confirm that no order items still reference product 10
SELECT *
FROM order_items
WHERE product_id = 10;

# Count the total number of customers
SELECT COUNT(*) AS total_customers
FROM customers;

# Calculate the total number of orders and total revenue
SELECT
    COUNT(DISTINCT orders.order_id) AS total_orders,
    SUM(order_items.quantity * products.price) AS total_revenue
FROM orders
JOIN order_items
    ON orders.order_id = order_items.order_id
JOIN products
    ON order_items.product_id = products.product_id;


# Calculate the average price of all products
SELECT AVG(price) AS average_price
FROM products;

# Find the most expensive product
SELECT product_name, price
FROM products
ORDER BY price DESC
LIMIT 1;

# Find the least expensive product
SELECT product_name, price
FROM products
ORDER BY price ASC
LIMIT 1;

# Count how many orders each customer has placed
SELECT
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    COUNT(orders.order_id) AS order_count
FROM customers
LEFT JOIN orders
    ON customers.customer_id = orders.customer_id
GROUP BY
    customers.customer_id,
    customers.first_name,
    customers.last_name;
    
    
# Remove the extra 10 units added by the second update
UPDATE products
SET stock = stock - 10
WHERE product_id = 1;    
    
# Check Gaming Chair's current stock
SELECT product_id, product_name, stock
FROM products
WHERE product_id = 1;    
    