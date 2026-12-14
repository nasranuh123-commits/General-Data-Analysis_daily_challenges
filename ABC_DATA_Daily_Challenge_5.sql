# ABC_DATA Daily Challenge 5
# Views, Triggers and Stored Procedures

# Select the existing ABC_DATA database

USE ABC_DATA;

# Check the structure of the customers table

DESCRIBE customers;

# Check the structure of the products table

DESCRIBE products;

# Check the structure of the orders table

DESCRIBE orders;

# Check the structure of the order_items table

DESCRIBE order_items;

# Question 1: Create a view showing each customer's order summary

CREATE OR REPLACE VIEW customer_order_summary AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COALESCE(SUM(oi.quantity), 0) AS total_quantity_purchased,
    COALESCE(SUM(oi.quantity * p.price), 0) AS total_spent
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
LEFT JOIN products p
    ON oi.product_id = p.product_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name;

# Display the customer order summary

SELECT * FROM customer_order_summary;


# Question 2: Create a view showing product sales and remaining stock

CREATE OR REPLACE VIEW product_sales_summary AS
SELECT
    p.product_id,
    p.product_name,
    COALESCE(SUM(oi.quantity), 0) AS total_quantity_sold,
    COALESCE(SUM(oi.quantity * p.price), 0) AS total_revenue,
    p.stock AS remaining_stock
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.price,
    p.stock;

# Display the product sales summary

SELECT * FROM product_sales_summary;

# Question 3: Create a view showing customers who spent more than 150

CREATE OR REPLACE VIEW high_value_customers AS
SELECT *
FROM customer_order_summary
WHERE total_spent > 150;

# Display high-value customers

SELECT * FROM high_value_customers;

# Question 4: Create a trigger that automatically reduces product stock after an order item is inserted

DROP TRIGGER IF EXISTS reduce_product_stock;

DELIMITER $$

CREATE TRIGGER reduce_product_stock
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;
END$$

DELIMITER ;

# Question 5: Prevent inserting an order item when the requested quantity exceeds available stock

DROP TRIGGER IF EXISTS check_stock_before_insert;

DELIMITER $$

CREATE TRIGGER check_stock_before_insert
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE v_stock INT;

    SET v_stock = NULL;

    SELECT stock
    INTO v_stock
    FROM products
    WHERE product_id = NEW.product_id;

    IF NEW.quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be greater than zero';

    ELSEIF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product does not exist';

    ELSEIF NEW.quantity > v_stock THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock available';
    END IF;
END$$

DELIMITER ;

# Question 5: Prevent updating an order item to a quantity greater than the available stock

DROP TRIGGER IF EXISTS check_stock_before_update;

DELIMITER $$

CREATE TRIGGER check_stock_before_update
BEFORE UPDATE ON order_items
FOR EACH ROW
BEGIN
    DECLARE v_stock INT;

    SET v_stock = NULL;

    SELECT stock
    INTO v_stock
    FROM products
    WHERE product_id = OLD.product_id;

    IF NEW.quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be greater than zero';

    ELSEIF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product does not exist';

    ELSEIF NEW.quantity > (v_stock + OLD.quantity) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock available';
    END IF;
END$$

DELIMITER ;


# Question 5: Adjust product stock after an order item's quantity is updated

DROP TRIGGER IF EXISTS adjust_stock_after_update;

DELIMITER $$

CREATE TRIGGER adjust_stock_after_update
AFTER UPDATE ON order_items
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock = stock + OLD.quantity - NEW.quantity
    WHERE product_id = OLD.product_id;
END$$

DELIMITER ;


# Question 6: Create a table to record deleted orders

CREATE TABLE IF NOT EXISTS deleted_orders_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    customer_id INT,
    order_date DATETIME,
    deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

# Question 6: Create a trigger that records an order before it is deleted

DROP TRIGGER IF EXISTS log_deleted_orders;

DELIMITER $$

CREATE TRIGGER log_deleted_orders
BEFORE DELETE ON orders
FOR EACH ROW
BEGIN
    INSERT INTO deleted_orders_log (
        order_id,
        customer_id,
        order_date
    )
    VALUES (
        OLD.order_id,
        OLD.customer_id,
        OLD.order_date
    );
END$$

DELIMITER ;


# Question 7: Create a procedure to add a new customer

DROP PROCEDURE IF EXISTS add_new_customer;

DELIMITER $$

CREATE PROCEDURE add_new_customer(
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_email VARCHAR(100)
)
BEGIN
    INSERT INTO customers (
        first_name,
        last_name,
        email
    )
    VALUES (
        p_first_name,
        p_last_name,
        p_email
    );
END$$

DELIMITER ;

# Question 7: Test the add_new_customer procedure

CALL add_new_customer(
    'Challenge',
    'Five Test',
    CONCAT('challenge5_', UUID(), '@example.com')
);

# Display the most recently added customer

SELECT *
FROM customers
ORDER BY customer_id DESC
LIMIT 1;


# Question 8: Create a procedure to calculate a customer's total spending

DROP PROCEDURE IF EXISTS get_customer_total_spent;

DELIMITER $$

CREATE PROCEDURE get_customer_total_spent(
    IN p_customer_id INT
)
BEGIN
    SELECT
        p_customer_id AS customer_id,
        COALESCE(SUM(oi.quantity * p.price), 0) AS total_spent
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    WHERE o.customer_id = p_customer_id;
END$$

DELIMITER ;

# Question 8: Test the total spending procedure

SET @test_customer_id = (
    SELECT customer_id
    FROM customers
    ORDER BY customer_id DESC
    LIMIT 1
);

CALL get_customer_total_spent(@test_customer_id);


# Question 9: Create a procedure to increase product stock

DROP PROCEDURE IF EXISTS restock_product;

DELIMITER $$

CREATE PROCEDURE restock_product(
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Restock quantity must be greater than zero';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM products
        WHERE product_id = p_product_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product does not exist';
    END IF;

    UPDATE products
    SET stock = stock + p_quantity
    WHERE product_id = p_product_id;
END$$

DELIMITER ;

# Bonus: Create a procedure that creates an order and checks stock availability

DROP PROCEDURE IF EXISTS create_order;

DELIMITER $$

CREATE PROCEDURE create_order(
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_customer_exists INT DEFAULT 0;
    DECLARE v_product_exists INT DEFAULT 0;
    DECLARE v_stock INT DEFAULT 0;
    DECLARE v_order_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order quantity must be greater than zero';
    END IF;

    SELECT COUNT(*)
    INTO v_customer_exists
    FROM customers
    WHERE customer_id = p_customer_id;

    IF v_customer_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer does not exist';
    END IF;

    SELECT COUNT(*)
    INTO v_product_exists
    FROM products
    WHERE product_id = p_product_id;

    IF v_product_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product does not exist';
    END IF;

    SELECT stock
    INTO v_stock
    FROM products
    WHERE product_id = p_product_id;

    IF p_quantity > v_stock THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock for this order';
    END IF;

    INSERT INTO orders (customer_id)
    VALUES (p_customer_id);

    SET v_order_id = LAST_INSERT_ID();

    INSERT INTO order_items (
        order_id,
        product_id,
        quantity
    )
    VALUES (
        v_order_id,
        p_product_id,
        p_quantity
    );

    COMMIT;
END$$

DELIMITER ;


# Final test: Restock a product by adding 5 units

SET @test_product_id = (
    SELECT product_id
    FROM products
    ORDER BY product_id
    LIMIT 1
);

CALL restock_product(@test_product_id, 5);

# Check the updated product stock

SELECT *
FROM products
WHERE product_id = @test_product_id;

# Final test: Create an order using the test customer and product

CALL create_order(
    @test_customer_id,
    @test_product_id,
    1
);

# Check the newly created order

SELECT *
FROM orders
ORDER BY order_id DESC
LIMIT 1;

# Check the order item that was inserted

SELECT *
FROM order_items
ORDER BY order_id DESC
LIMIT 1;

# Check the product stock after the order

SELECT *
FROM products
WHERE product_id = @test_product_id;



# Final test: Check the test customer's total spending

CALL get_customer_total_spent(@test_customer_id);


# Test stock protection: This should fail if the quantity exceeds available stock

CALL create_order(
    @test_customer_id,
    @test_product_id,
    999999
);