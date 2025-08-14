-- SIMPLE Task 6: Subqueries & Nested Queries

-- (Optional) DROP DATABASE IF EXISTS subquery_lab;
-- (Optional) CREATE DATABASE subquery_lab;
-- (Optional) USE subquery_lab;

-- 1) Create tables
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(50),
    city VARCHAR(50)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    name VARCHAR(50),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE order_items (
    order_id INT,
    product_id INT,
    qty INT,
    unit_price DECIMAL(10,2),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 2) Insert sample data
INSERT INTO customers VALUES
(1,'Aarav','Chennai'),
(2,'Diya','Bengaluru'),
(3,'Ishaan','Hyderabad');

INSERT INTO products VALUES
(10,'Phone X','Electronics',60000),
(11,'Laptop Z','Electronics',90000),
(12,'Book A','Books',500);

INSERT INTO orders VALUES
(101,1,'2025-07-01'),
(102,2,'2025-07-02'),
(103,1,'2025-07-03');

INSERT INTO order_items VALUES
(101,10,1,60000),
(101,12,2,500),
(102,11,1,90000),
(103,12,1,500);

-- 3) Queries

-- a) Scalar subquery: total amount of each order
SELECT o.order_id,
       (SELECT SUM(qty * unit_price)
        FROM order_items oi
        WHERE oi.order_id = o.order_id) AS total_amount
FROM orders o;

-- b) Subquery in WHERE: customers who bought 'Electronics'
SELECT DISTINCT c.name
FROM customers c
WHERE c.customer_id IN (
    SELECT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE p.category = 'Electronics'
);

-- c) EXISTS: customers with any order > 50,000
SELECT c.name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.customer_id = c.customer_id
    GROUP BY o.order_id
    HAVING SUM(qty * unit_price) > 50000
);

-- d) NOT EXISTS: products never ordered
SELECT p.name
FROM products p
WHERE NOT EXISTS (
    SELECT 1 FROM order_items oi
    WHERE oi.product_id = p.product_id
);
