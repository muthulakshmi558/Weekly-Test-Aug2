-- Create Database
CREATE DATABASE GadgetStoreDB;
USE GadgetStoreDB;

-- Categories Table
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

-- Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    category_id INT,
    price DECIMAL(10,2),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    email VARCHAR(100),
    location VARCHAR(100)
);

-- Orders Table
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    product_id INT,
    order_date DATE,
    quantity INT,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Insert Categories
INSERT INTO categories (category_name) VALUES 
('Smartphones'), ('Laptops'), ('Accessories');

-- Insert Products
INSERT INTO products (name, category_id, price) VALUES
('iPhone 13', 1, 70000),
('Samsung Galaxy S21', 1, 65000),
('MacBook Air', 2, 95000),
('Dell XPS 13', 2, 88000),
('Wireless Mouse', 3, 1500),
('USB-C Hub', 3, 2500);

-- Insert Customers
INSERT INTO customers (name, email, location) VALUES
('Amit', 'amit@example.com', 'Chennai'),
('Priya', 'priya@example.com', 'Mumbai'),
('Rahul', 'rahul@example.com', 'Delhi'),
('Sneha', 'sneha@example.com', 'Bangalore');

-- Insert Orders
INSERT INTO orders (customer_id, product_id, order_date, quantity, total_amount) VALUES
(1, 1, '2025-07-01', 1, 70000),
(2, 2, '2025-07-02', 1, 65000),
(3, 3, '2025-07-03', 1, 95000),
(4, 5, '2025-07-04', 2, 3000),
(1, 6, '2025-07-05', 1, 2500),
(2, 4, '2025-07-06', 1, 88000),
(3, 1, '2025-07-07', 1, 70000);

SELECT DISTINCT location FROM customers;

SELECT * 
FROM orders 
WHERE total_amount BETWEEN 70000 AND 100000;

SELECT name
FROM customers
WHERE customer_id NOT IN (
  SELECT DISTINCT o.customer_id
  FROM orders o
  JOIN products p ON o.product_id = p.product_id
  WHERE p.category_id = (
    SELECT category_id FROM categories WHERE category_name = 'Accessories'
  )
);

SELECT 
  MAX(total_amount) AS highest_order,
  MIN(total_amount) AS lowest_order
FROM orders;

SELECT 
  p.name AS product_name,
  c.category_name,
  p.price
FROM products p
JOIN categories c ON p.category_id = c.category_id;

SELECT 
  p.name AS product_name,
  SUM(o.quantity) AS total_units_sold
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_id, p.name
ORDER BY total_units_sold DESC;

SELECT 
  c.name,
  SUM(o.total_amount) AS total_spent,
  CASE 
    WHEN SUM(o.total_amount) > 150000 THEN 'VIP'
    ELSE 'Regular'
  END AS customer_type
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name;
