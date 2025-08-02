-- Create Database
CREATE DATABASE restaurant_orders;
USE restaurant_orders;

-- Table: Customers
CREATE TABLE customers_details (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    join_date DATE
);

-- Table: Staff
CREATE TABLE staff (
    staff_id INT PRIMARY KEY,
    name VARCHAR(100),
    role VARCHAR(50) -- e.g., 'Waiter', 'Manager'
);

-- Table: Menu Items
CREATE TABLE menu_items (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

-- Table: Orders
CREATE TABLE orders_details (
    order_id INT PRIMARY KEY,
    customer_id INT,
    staff_id INT,
    item_id INT,
    quantity INT,
    order_type VARCHAR(20), -- 'Dine-in' or 'Delivery'
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers_details(customer_id),
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

-- INSERT: Customers
INSERT INTO customers_details (customer_id, name, join_date) VALUES
(1, 'Ravi Kumar', '2025-01-01'),
(2, 'Sneha Patel', '2025-02-10'),
(3, 'Ajay Singh', '2025-03-05');

-- INSERT: Staff
INSERT INTO staff (staff_id, name, role) VALUES
(1, 'Vikram', 'Waiter'),
(2, 'Neha', 'Waiter'),
(3, 'Arjun', 'Manager');

-- INSERT: Menu Items
INSERT INTO menu_items (item_id, item_name, category, price) VALUES
(1, 'Margherita Pizza', 'Pizza', 300.00),
(2, 'Farmhouse Pizza', 'Pizza', 400.00),
(3, 'Pasta Alfredo', 'Pasta', 350.00),
(4, 'Garlic Bread', 'Starter', 150.00),
(5, 'Coke', 'Beverage', 60.00);

-- INSERT: Orders
INSERT INTO orders_details (order_id, customer_id, staff_id, item_id, quantity, order_type, order_date) VALUES
(1, 1, 1, 1, 2, 'Dine-in', '2025-07-01'),
(2, 2, 2, 3, 1, 'Dine-in', '2025-07-03'),
(3, 3, 1, 2, 1, 'Delivery', '2025-07-05'),
(4, 1, 2, 5, 3, 'Dine-in', '2025-07-10'),
(5, 1, 1, 4, 1, 'Delivery', '2025-07-15'),
(6, 1, 1, 3, 1, 'Dine-in', '2025-07-20');

SELECT 
    o.order_id,
    c.name AS customer_name,
    s.name AS staff_name,
    s.role,
    m.item_name,
    o.quantity,
    o.order_type
FROM orders_details o
JOIN customers_details c ON o.customer_id = c.customer_id
JOIN staff s ON o.staff_id = s.staff_id
JOIN menu_items m ON o.item_id = m.item_id;

SELECT *
FROM menu_items
WHERE item_name LIKE '%Pizza%';

SELECT 
    s.staff_id,
    s.name AS staff_name,
    COUNT(o.order_id) AS total_orders
FROM staff s
JOIN orders_details o ON s.staff_id = o.staff_id
GROUP BY s.staff_id, s.name;

SELECT 
    c.name AS customer_name,
    m.item_name,
    o.quantity,
    (m.price * o.quantity) AS total_amount
FROM orders_details o
JOIN customers_details c ON o.customer_id = c.customer_id
JOIN menu_items m ON o.item_id = m.item_id
ORDER BY total_amount DESC, customer_name ASC;

SELECT 
    c.customer_id,
    c.name,
    COUNT(o.order_id) AS total_orders,
    CASE
        WHEN COUNT(o.order_id) > 2 THEN 'Returning'
        ELSE 'New'
    END AS customer_status
FROM customers_details c
LEFT JOIN orders_details o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name;

SELECT customer_id, name
FROM customers_details
WHERE customer_id IN (
    SELECT customer_id
    FROM orders_details
    GROUP BY customer_id
    HAVING COUNT(order_id) > 5
);

-- Dine-in Orders
SELECT order_id, customer_id, order_type, order_date
FROM orders_details
WHERE order_type = 'Dine-in'

UNION

-- Delivery Orders
SELECT order_id, customer_id, order_type, order_date
FROM orders_details
WHERE order_type = 'Delivery';
