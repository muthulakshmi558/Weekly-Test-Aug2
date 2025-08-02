-- 1. Create Database
CREATE DATABASE bookstore_analysis;
USE bookstore_analysis;

-- 2. Authors Table
CREATE TABLE authors (
    author_id INT PRIMARY KEY,
    name VARCHAR(100),
    country VARCHAR(50)
);

-- 3. Books Table
CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(200),
    genre VARCHAR(50),
    author_id INT,
    price DECIMAL(10,2),
    format VARCHAR(20), -- 'Physical' or 'eBook'
    FOREIGN KEY (author_id) REFERENCES authors(author_id)
);

-- 4. Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    registered_date DATE
);

-- 5. Orders Table
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    book_id INT,
    customer_id INT,
    order_date DATE,
    quantity INT,
    total_price DECIMAL(10,2),
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- AUTHORS
INSERT INTO authors (author_id, name, country) VALUES
(1, 'George Orwell', 'UK'),
(2, 'J.K. Rowling', 'UK'),
(3, 'Yuval Noah Harari', 'Israel'),
(4, 'Stephen King', 'USA');

-- BOOKS
INSERT INTO books (book_id, title, genre, author_id, price, format) VALUES
(1, '1984', 'Dystopian', 1, 350.00, 'Physical'),
(2, 'Animal Farm', 'Satire', 1, 250.00, 'eBook'),
(3, 'Harry Potter and the Sorcerer''s Stone', 'Fantasy', 2, 500.00, 'Physical'),
(4, 'Sapiens', 'Non-Fiction', 3, 600.00, 'Physical'),
(5, 'It', 'Horror', 4, 450.00, 'eBook');

-- CUSTOMERS
INSERT INTO customers (customer_id, name, email, registered_date) VALUES
(1, 'Arun Kumar', 'arun@example.com', '2024-11-12'),
(2, 'Meena R', 'meena@example.com', '2025-01-05'),
(3, 'Rahul Dev', 'rahul@example.com', '2025-04-20');

-- ORDERS
INSERT INTO orders (order_id, book_id, customer_id, order_date, quantity, total_price) VALUES
(1, 1, 1, '2025-01-15', 2, 700.00),
(2, 3, 2, '2025-02-10', 1, 500.00),
(3, 4, 3, '2025-05-02', 1, 600.00),
(4, 1, 3, '2025-06-01', 1, 350.00),
(5, 5, 2, '2025-06-28', 1, 450.00);

SELECT * 
FROM books
WHERE genre = 'Science Fiction';

SELECT *
FROM orders
WHERE order_date BETWEEN '2025-01-01' AND '2025-06-30';

SELECT *
FROM books
WHERE book_id NOT IN (
    SELECT DISTINCT book_id FROM orders
);

SELECT 
    b.book_id,
    b.title,
    SUM(o.total_price) AS revenue,
    CASE
        WHEN SUM(o.total_price) >= 10000 THEN 'High'
        WHEN SUM(o.total_price) BETWEEN 5000 AND 9999 THEN 'Medium'
        ELSE 'Low'
    END AS sales_performance
FROM books b
JOIN orders o ON b.book_id = o.book_id
GROUP BY b.book_id, b.title;

SELECT 
    b.title,
    a.name AS author,
    SUM(o.total_price) AS revenue
FROM books b
JOIN authors a ON b.author_id = a.author_id
JOIN orders o ON b.book_id = o.book_id
GROUP BY b.book_id, b.title, a.name
ORDER BY revenue DESC, a.name ASC;

-- Physical sales
SELECT b.book_id, b.title, 'Physical' AS format, SUM(o.total_price) AS revenue
FROM books b
JOIN orders o ON b.book_id = o.book_id
WHERE b.format = 'Physical'
GROUP BY b.book_id, b.title

UNION

-- eBook sales
SELECT b.book_id, b.title, 'eBook' AS format, SUM(o.total_price) AS revenue
FROM books b
JOIN orders o ON b.book_id = o.book_id
WHERE b.format = 'eBook'
GROUP BY b.book_id, b.title;


