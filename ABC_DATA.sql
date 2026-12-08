CREATE DATABASE ABC_DATA;
USE ABC_DATA;

SHOW TABLES;
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    stock INT NOT NULL CHECK (stock > 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
    ON DELETE CASCADE
);
CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),

    PRIMARY KEY (order_id, product_id),

    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
    ON DELETE CASCADE,

    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
    ON DELETE CASCADE
);
INSERT INTO customers (first_name, last_name, email) VALUES
('John', 'Doe', 'john.doe@email.com'),
('Jane', 'Smith', 'jane.smith@email.com'),
('Michael', 'Brown', 'michael.brown@email.com'),
('Emily', 'Davis', 'emily.davis@email.com'),
('Daniel', 'Wilson', 'daniel.wilson@email.com'),
('Olivia', 'Taylor', 'olivia.taylor@email.com'),
('James', 'Anderson', 'james.anderson@email.com'),
('Sophia', 'Thomas', 'sophia.thomas@email.com'),
('William', 'Jackson', 'william.jackson@email.com'),
('Isabella', 'White', 'isabella.white@email.com');

INSERT INTO products (product_name, price, stock) VALUES
('Gaming Chair', 250.00, 12),
('Bluetooth Speaker', 180.00, 25),
('Wireless Router', 130.00, 18),
('Mechanical Keyboard', 95.00, 30),
('USB-C Hub', 60.00, 40),
('Smartwatch', 320.00, 20),
('Portable SSD', 210.00, 22),
('Office Desk', 450.00, 10),
('LED Desk Lamp', 45.00, 35),
('Noise Cancelling Earbuds', 275.00, 16);

INSERT INTO orders (customer_id, order_date) VALUES
(1, '2023-06-01'),
(2, '2023-06-02'),
(3, '2023-06-03'),
(1, '2023-06-05'),
(4, '2023-06-06'),
(5, '2023-06-07'),
(6, '2023-06-08'),
(7, '2023-06-09'),
(8, '2023-06-10'),
(9, '2023-06-11'),
(10, '2023-06-12');

INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1, 1, 1),
(1, 4, 2),
(2, 2, 1),
(2, 5, 1),
(3, 3, 2),
(3, 6, 1),
(4, 1, 1),
(4, 10, 2),
(5, 8, 1),
(6, 7, 1),
(6, 4, 1),
(7, 9, 2),
(8, 2, 1),
(9, 5, 3),
(10, 6, 1),
(11, 3, 2);

SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT
    orders.order_id,
    customers.first_name,
    customers.last_name,
    orders.order_date
FROM orders
JOIN customers
ON orders.customer_id = customers.customer_id;

SELECT
    order_items.order_id,
    products.product_name,
    order_items.quantity
FROM order_items
JOIN products
ON order_items.product_id = products.product_id;

INSERT INTO products (product_name, price, stock)
VALUES ('Test Product', 0, 10);

INSERT INTO order_items (order_id, product_id, quantity)
VALUES (1, 1, -2);

DELETE FROM products
WHERE product_id > 10;

DELETE FROM orders
WHERE order_id > 11;

SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;


