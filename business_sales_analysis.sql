
/* =====================================================
   PROJECT: BUSINESS SALES & CUSTOMER PERFORMANCE ANALYSIS
   TECHNOLOGY: MySQL 8.4
   LEVEL: INTERMEDIATE
   ===================================================== */


/* -----------------------------------------------------
   1. DATABASE TABLE CREATION
   ----------------------------------------------------- */

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50),
    email VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    order_date DATE,
    quantity INT,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


/* -----------------------------------------------------
   2. IMPORT SAMPLE BUSINESS DATA
   ----------------------------------------------------- */

INSERT INTO customers VALUES
(1, 'Arun Kumar', 'Chennai', 'arun@gmail.com'),
(2, 'Priya Sharma', 'Bangalore', 'priya@gmail.com'),
(3, 'Rahul Raj', 'Chennai', 'rahul@gmail.com'),
(4, 'Sneha Devi', 'Coimbatore', 'sneha@gmail.com'),
(5, 'Karthik M', 'Madurai', 'karthik@gmail.com'),
(6, 'Divya S', 'Bangalore', 'divya@gmail.com'),
(7, 'Vijay R', 'Chennai', 'vijay@gmail.com'),
(8, 'Anitha P', 'Trichy', 'anitha@gmail.com');

INSERT INTO products VALUES
(101, 'Laptop', 'Electronics', 55000),
(102, 'Smartphone', 'Electronics', 25000),
(103, 'Headphones', 'Accessories', 2000),
(104, 'Keyboard', 'Accessories', 1500),
(105, 'Office Chair', 'Furniture', 8000),
(106, 'Monitor', 'Electronics', 12000);

INSERT INTO orders VALUES
(1001, 1, 101, '2026-01-05', 1, 55000),
(1002, 2, 102, '2026-01-08', 2, 50000),
(1003, 3, 103, '2026-01-10', 3, 6000),
(1004, 4, 104, '2026-01-12', 2, 3000),
(1005, 5, 105, '2026-01-15', 1, 8000),
(1006, 6, 106, '2026-01-18', 2, 24000),
(1007, 1, 102, '2026-02-02', 1, 25000),
(1008, 7, 101, '2026-02-05', 1, 55000),
(1009, 8, 103, '2026-02-10', 2, 4000),
(1010, 2, 106, '2026-02-15', 1, 12000),
(1011, 3, 105, '2026-02-20', 2, 16000),
(1012, 4, 102, '2026-03-01', 1, 25000),
(1013, 5, 104, '2026-03-05', 4, 6000),
(1014, 6, 101, '2026-03-10', 1, 55000),
(1015, 7, 103, '2026-03-15', 5, 10000);


/* -----------------------------------------------------
   3. BASIC DATA EXPLORATION - SELECT
   ----------------------------------------------------- */

SELECT * FROM customers;

SELECT * FROM products;

SELECT * FROM orders;


/* -----------------------------------------------------
   4. DATA FILTERING - WHERE
   ----------------------------------------------------- */

-- Customers from Chennai

SELECT *
FROM customers
WHERE city = 'Chennai';

-- Orders above Rs. 20,000

SELECT *
FROM orders
WHERE total_amount > 20000;

-- Products in Electronics category

SELECT *
FROM products
WHERE category = 'Electronics';


/* -----------------------------------------------------
   5. SORTING - ORDER BY
   ----------------------------------------------------- */

-- Highest revenue orders

SELECT *
FROM orders
ORDER BY total_amount DESC;

-- Products sorted by price

SELECT *
FROM products
ORDER BY price DESC;


/* -----------------------------------------------------
   6. AGGREGATE FUNCTIONS
   ----------------------------------------------------- */

-- Total revenue

SELECT SUM(total_amount) AS total_revenue
FROM orders;

-- Average order value

SELECT ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders;

-- Total number of orders

SELECT COUNT(*) AS total_orders
FROM orders;

-- Highest and lowest order values

SELECT
    MAX(total_amount) AS highest_order,
    MIN(total_amount) AS lowest_order
FROM orders;


/* -----------------------------------------------------
   7. SALES ANALYSIS USING GROUP BY
   ----------------------------------------------------- */

-- Revenue by month

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- Revenue by product category

SELECT
    p.category,
    SUM(o.total_amount) AS category_revenue,
    SUM(o.quantity) AS units_sold
FROM orders o
JOIN products p
ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Sales by customer city

SELECT
    c.city,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_revenue
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.city
ORDER BY total_revenue DESC;


/* -----------------------------------------------------
   8. TABLE JOINS - CUSTOMER ANALYSIS
   ----------------------------------------------------- */

-- Complete order details with customer and product names

SELECT
    o.order_id,
    c.customer_name,
    c.city,
    p.product_name,
    p.category,
    o.quantity,
    o.total_amount,
    o.order_date
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id
INNER JOIN products p
ON o.product_id = p.product_id
ORDER BY o.order_date;

-- Customer-wise purchase performance

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS orders_placed,
    COALESCE(SUM(o.total_amount), 0) AS total_spending
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spending DESC;


/* -----------------------------------------------------
   9. PRODUCT PERFORMANCE ANALYSIS
   ----------------------------------------------------- */

SELECT
    p.product_name,
    p.category,
    SUM(o.quantity) AS total_units_sold,
    SUM(o.total_amount) AS total_revenue
FROM products p
INNER JOIN orders o
ON p.product_id = o.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC;


/* -----------------------------------------------------
   10. BUSINESS PERFORMANCE METRICS
   ----------------------------------------------------- */

-- Overall business performance

SELECT
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_units_sold,
    SUM(total_amount) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders;

-- Top 5 customers by spending

SELECT
    c.customer_name,
    c.city,
    SUM(o.total_amount) AS customer_revenue
FROM customers c
INNER JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY customer_revenue DESC
LIMIT 5;

-- Highest revenue generating product

SELECT
    p.product_name,
    SUM(o.total_amount) AS product_revenue
FROM products p
INNER JOIN orders o
ON p.product_id = o.product_id
GROUP BY p.product_id, p.product_name
ORDER BY product_revenue DESC
LIMIT 1;


/* -----------------------------------------------------
   11. DATA QUALITY CHECKS
   ----------------------------------------------------- */

-- Check duplicate order IDs

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Check invalid or missing order values

SELECT *
FROM orders
WHERE quantity IS NULL
   OR total_amount IS NULL
   OR quantity <= 0
   OR total_amount < 0;


/* -----------------------------------------------------
   12. FINAL BUSINESS INSIGHTS
   ----------------------------------------------------- */

-- Revenue and order summary by month

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    SUM(total_amount) AS revenue,
    COUNT(*) AS orders,
    CASE
        WHEN SUM(total_amount) >= 100000 THEN 'High Performance'
        WHEN SUM(total_amount) >= 50000 THEN 'Medium Performance'
        ELSE 'Low Performance'
    END AS performance_level
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;
SELECT
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_units_sold,
    SUM(total_amount) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders;

/* =====================================================
   END OF BUSINESS DATA ANALYSIS PROJECT
   ===================================================== */

