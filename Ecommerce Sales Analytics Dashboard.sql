
-- E-Commerce Sales & Analytics Database
-- Basic schema + sample data + queries

CREATE DATABASE ecommerce_db;
USE ecommerce_db;

-- Customers
CREATE TABLE customers (
    cust_id INT PRIMARY KEY,
    first_name VARCHAR(40),
    last_name VARCHAR(40),
    email VARCHAR(100),
    city VARCHAR(50),
    join_date DATE
);

-- Products
CREATE TABLE products (
    prod_id INT PRIMARY KEY,
    prod_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2),
    cost DECIMAL(10,2)
);

-- Orders
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    cust_id INT,
    order_date DATE,
    payment_method VARCHAR(30),
    FOREIGN KEY (cust_id) REFERENCES customers(cust_id)
);

-- Order items
CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT,
    prod_id INT,
    qty INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (prod_id) REFERENCES products(prod_id)
);

-- Payments
CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT,
    method VARCHAR(30),
    status VARCHAR(20),
    amount DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Stock
CREATE TABLE stock (
    prod_id INT PRIMARY KEY,
    qty_in_stock INT,
    FOREIGN KEY (prod_id) REFERENCES products(prod_id)
);

-- Returns
CREATE TABLE returns (
    return_id INT PRIMARY KEY,
    item_id INT,
    return_date DATE,
    reason VARCHAR(100),
    FOREIGN KEY (item_id) REFERENCES order_items(item_id)
);

-- Sample Data
INSERT INTO customers VALUES
(1, 'Amit', 'Sharma', 'amit.s@example.com', 'Delhi', '2023-01-15'),
(2, 'Priya', 'Verma', 'priya.v@example.com', 'Mumbai', '2023-02-20'),
(3, 'Rahul', 'Mehta', 'rahul.m@example.com', 'Bangalore', '2023-03-05'),
(4, 'Sneha', 'Gupta', 'sneha.g@example.com', 'Delhi', '2023-04-12'),
(5, 'Karan', 'Singh', 'karan.s@example.com', 'Chennai', '2023-05-18');

INSERT INTO products VALUES
(1, 'Laptop HP 15s', 'Electronics', 55990, 46500),
(2, 'OnePlus Nord CE', 'Electronics', 19999, 15500),
(3, 'Nike Air Zoom', 'Footwear', 2999, 1800),
(4, 'Casio MTP Watch', 'Accessories', 4499, 2800),
(5, 'JBL Tune 510BT', 'Electronics', 1799, 950);

INSERT INTO orders VALUES
(101, 1, '2023-06-01', 'Credit Card'),
(102, 2, '2023-06-03', 'UPI'),
(103, 1, '2023-06-10', 'Cash on Delivery'),
(104, 3, '2023-07-01', 'Credit Card'),
(105, 4, '2023-07-05', 'UPI');

INSERT INTO order_items VALUES
(1, 101, 1, 1, 55990),
(2, 101, 3, 2, 2999),
(3, 102, 2, 1, 19999),
(4, 103, 5, 3, 1799),
(5, 104, 4, 1, 4499),
(6, 105, 1, 1, 55990);

INSERT INTO payments VALUES
(1, 101, 'Credit Card', 'Success', 61988),
(2, 102, 'UPI', 'Success', 19999),
(3, 103, 'Cash on Delivery', 'Pending', 5397),
(4, 104, 'Credit Card', 'Success', 4499),
(5, 105, 'UPI', 'Success', 55990);

INSERT INTO stock VALUES
(1, 4),
(2, 8),
(3, 18),
(4, 14),
(5, 7);

INSERT INTO returns VALUES
(1, 2, '2023-06-15', 'Size issue'),
(2, 4, '2023-06-20', 'Defective');

-- Queries

-- 1. Customers from Delhi
SELECT * FROM customers WHERE city = 'Delhi';

-- 2. Products over ₹1000
SELECT * FROM products WHERE price > 1000;

-- 3. Orders count by city
SELECT c.city, COUNT(o.order_id) AS total_orders
FROM orders o
JOIN customers c ON o.cust_id = c.cust_id
GROUP BY c.city;

-- 4. Top 5 customers by spend
SELECT c.first_name, c.last_name, SUM(oi.qty * oi.unit_price) AS total_spent
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.cust_id = c.cust_id
GROUP BY c.cust_id
ORDER BY total_spent DESC
LIMIT 5;

-- 5. Month-wise sales
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(oi.qty * oi.unit_price) AS total_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY month;

-- 6. Top 3 products by qty sold
SELECT p.prod_name, SUM(oi.qty) AS total_qty,
RANK() OVER (ORDER BY SUM(oi.qty) DESC) AS rnk
FROM order_items oi
JOIN products p ON oi.prod_id = p.prod_id
GROUP BY p.prod_id
LIMIT 3;

-- 7. Avg order value per customer
SELECT c.cust_id, c.first_name, c.last_name,
AVG(order_total) AS avg_order_value
FROM (
    SELECT o.order_id, o.cust_id, SUM(oi.qty * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id
) order_summary
JOIN customers c ON order_summary.cust_id = c.cust_id
GROUP BY c.cust_id;

-- 8. Repeat customers
SELECT c.cust_id, c.first_name, c.last_name, COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.cust_id = o.cust_id
GROUP BY c.cust_id
HAVING total_orders > 1;

-- 9. Low stock items
SELECT p.prod_name, s.qty_in_stock
FROM stock s
JOIN products p ON s.prod_id = p.prod_id
WHERE s.qty_in_stock < 10;

-- 10. Customer lifetime value
SELECT c.cust_id, c.first_name, c.last_name,
SUM(oi.qty * oi.unit_price) AS lifetime_value
FROM customers c
JOIN orders o ON c.cust_id = o.cust_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY c.cust_id;

-- 11. Products never ordered
SELECT p.prod_name
FROM products p
LEFT JOIN order_items oi ON p.prod_id = oi.prod_id
WHERE oi.prod_id IS NULL;

-- 12. Compare monthly sales (2023 vs 2024)
SELECT DATE_FORMAT(order_date, '%m') AS month,
SUM(CASE WHEN YEAR(order_date) = 2024 THEN oi.qty * oi.unit_price ELSE 0 END) AS sales_2024,
SUM(CASE WHEN YEAR(order_date) = 2023 THEN oi.qty * oi.unit_price ELSE 0 END) AS sales_2023
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY month;

-- 13. Return rate per product
SELECT p.prod_name,
COUNT(r.return_id) AS total_returns,
COUNT(oi.item_id) AS total_sold,
ROUND((COUNT(r.return_id) / COUNT(oi.item_id)) * 100, 2) AS return_rate_percent
FROM products p
JOIN order_items oi ON p.prod_id = oi.prod_id
LEFT JOIN returns r ON oi.item_id = r.item_id
GROUP BY p.prod_id;

-- 14. Payment method share
SELECT method,
ROUND(SUM(amount) / (SELECT SUM(amount) FROM payments) * 100, 2) AS pct
FROM payments
GROUP BY method;

-- 15. View for monthly sales
CREATE VIEW v_monthly_sales AS
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
SUM(oi.qty * oi.unit_price) AS total_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY month;
