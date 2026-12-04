-- =====================================================================
-- DBMS Lab 08 | Isolation Level in Transaction Management
-- SRN : PES1UG25CS843
-- Name: Shakthi Raja G P
-- =====================================================================

-- ---------------------------------------------------------------------
-- (Optional, run ONCE as root) Create the MySQL account named <SRN>_<NAME>
-- ---------------------------------------------------------------------
-- CREATE USER 'PES1UG25CS843_ShakthiRaja'@'localhost' IDENTIFIED BY 'your_password';
-- GRANT ALL PRIVILEGES ON ecommerce_db.* TO 'PES1UG25CS843_ShakthiRaja'@'localhost';
-- FLUSH PRIVILEGES;
-- Login:  mysql -u PES1UG25CS843_ShakthiRaja -p
-- Then set the prompt in EVERY session window (mysql client command):
--   prompt \u@\h [\d]>\_

-- =====================================================================
-- Task 1: Check MySQL Isolation Level
-- =====================================================================
-- Q1.1 (Session 1)
SELECT @@SESSION.transaction_isolation AS session_isolation, @@GLOBAL.transaction_isolation AS global_isolation;
-- (MySQL 5.7 and older: SELECT @@SESSION.tx_isolation, @@GLOBAL.tx_isolation;)

-- =====================================================================
-- Task 2: Database Setup and Sample Data
-- =====================================================================
-- Q2.1 (Session 1)
CREATE DATABASE ecommerce_db;
USE ecommerce_db;
CREATE TABLE Customer (customer_id INT PRIMARY KEY AUTO_INCREMENT, full_name VARCHAR(100) NOT NULL, email VARCHAR(150) UNIQUE NOT NULL, city VARCHAR(50) NOT NULL);
CREATE TABLE Product (product_id INT PRIMARY KEY AUTO_INCREMENT, product_name VARCHAR(100) NOT NULL, category VARCHAR(50) NOT NULL, price DECIMAL(10,2) NOT NULL, stock_quantity INT NOT NULL, status ENUM('Active','Inactive') DEFAULT 'Active', INDEX idx_category (category));
CREATE TABLE Orders (order_id INT PRIMARY KEY AUTO_INCREMENT, customer_id INT NOT NULL, product_id INT NOT NULL, quantity INT NOT NULL, total_amount DECIMAL(12,2) NOT NULL, order_status ENUM('Pending','Confirmed','Cancelled') DEFAULT 'Pending', FOREIGN KEY (customer_id) REFERENCES Customer(customer_id), FOREIGN KEY (product_id) REFERENCES Product(product_id));
SHOW TABLES;

-- Q2.2 (Session 1)  -> expected: 3, 4 and 3 rows affected
INSERT INTO Customer (full_name, email, city) VALUES ('Ananya Rao', 'ananya.rao@example.com', 'Bengaluru'), ('Karan Mehta', 'karan.mehta@example.com', 'Mumbai'), ('Sofia Khan', 'sofia.khan@example.com', 'Delhi');
INSERT INTO Product (product_name, category, price, stock_quantity, status) VALUES ('Laptop Pro 14', 'Electronics', 85000.00, 20, 'Active'), ('Wireless Headphones', 'Electronics', 6500.00, 35, 'Active'), ('Office Chair', 'Furniture', 12000.00, 12, 'Active'), ('Mechanical Keyboard', 'Electronics', 4500.00, 25, 'Active');
INSERT INTO Orders (customer_id, product_id, quantity, total_amount, order_status) VALUES (1, 1, 1, 85000.00, 'Pending'), (2, 2, 2, 13000.00, 'Confirmed'), (3, 3, 1, 12000.00, 'Confirmed');
SELECT 'Customer' AS table_name, COUNT(*) AS rows_inserted FROM Customer UNION ALL SELECT 'Product', COUNT(*) FROM Product UNION ALL SELECT 'Orders', COUNT(*) FROM Orders;

-- Q2.3 (Session 1)
SELECT * FROM Customer;
SELECT * FROM Product;
SELECT * FROM Orders;

-- =====================================================================
-- Task 3: READ UNCOMMITTED  (open Session 2 now; run USE ecommerce_db; in it)
-- =====================================================================
-- Q3.1 (Session 1 - Transaction A)
SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
START TRANSACTION;
UPDATE Product SET stock_quantity = 5 WHERE product_id = 1;
-- *** DO NOT COMMIT ***

-- Q3.2 (Session 2 - Transaction B)
USE ecommerce_db;
SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
START TRANSACTION;
SELECT product_id, product_name, stock_quantity FROM Product WHERE product_id = 1;
-- Observation: shows stock_quantity = 5 (uncommitted value) -> DIRTY READ
ROLLBACK;
-- Q3.2 (Session 1 - Transaction A)
ROLLBACK;
SELECT product_id, product_name, stock_quantity FROM Product WHERE product_id = 1;
-- stock_quantity is back to 20

-- =====================================================================
-- Task 4: READ COMMITTED
-- =====================================================================
-- Q4.1 (Session 1 - Transaction A)
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT product_id, stock_quantity FROM Product WHERE product_id = 1;
-- -> 20

-- Q4.2 (Session 2 - Transaction B)
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
UPDATE Product SET stock_quantity = 18 WHERE product_id = 1;
COMMIT;

-- Q4.3 (Session 1 - Transaction A, same transaction)
SELECT product_id, stock_quantity FROM Product WHERE product_id = 1;
-- -> 18 (committed change is visible: non-repeatable read)
COMMIT;

-- =====================================================================
-- Task 5: REPEATABLE READ
-- =====================================================================
-- Q5.1 (Session 1 - Transaction A)
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT product_id, product_name, price, stock_quantity FROM Product WHERE category = 'Electronics' AND status = 'Active';
-- product 2 price -> 6500.00

-- Q5.2 (Session 2 - Transaction B)
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
UPDATE Product SET price = 7000.00 WHERE product_id = 2;
COMMIT;

-- Q5.3 (Session 1 - Transaction A, same transaction)
SELECT product_id, product_name, price, stock_quantity FROM Product WHERE category = 'Electronics' AND status = 'Active';
-- product 2 price STILL 6500.00 (consistent snapshot)
COMMIT;
SELECT product_id, product_name, price FROM Product WHERE product_id = 2;
-- after commit -> 7000.00

-- =====================================================================
-- Task 6: SERIALIZABLE
-- =====================================================================
-- Q6.1 (Session 1 - Transaction A)
SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
SELECT product_id, product_name, category, status FROM Product WHERE category = 'Electronics' AND status = 'Active';
-- *** keep Session 1 open ***

-- Q6.2 (Session 2 - Transaction B)
SET SESSION innodb_lock_wait_timeout = 120;  -- optional: gives you time to switch windows
SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
INSERT INTO Product (product_name, category, price, stock_quantity, status) VALUES ('USB-C Dock', 'Electronics', 8000.00, 15, 'Active');
-- INSERT hangs / waits for lock (blocked by Session 1's shared range locks)

-- Q6.3 (Session 1 - Transaction A)  -- switch quickly, before the timeout
COMMIT;

-- Q6.4 (Session 2 - Transaction B)
-- The waiting INSERT now completes: "Query OK, 1 row affected (N sec)"
COMMIT;

-- =====================================================================
-- Task 7: Verification Queries
-- =====================================================================
-- Q7.1 (Session 1)
SELECT * FROM Product;
SELECT o.order_id, c.full_name AS customer_name, p.product_name, o.quantity, o.total_amount, o.order_status FROM Orders o JOIN Customer c ON o.customer_id = c.customer_id JOIN Product p ON o.product_id = p.product_id ORDER BY o.order_id;
