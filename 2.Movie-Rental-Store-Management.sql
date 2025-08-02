-- Create database
CREATE DATABASE MovieRentalDB;
USE MovieRentalDB;

-- Genres Table
CREATE TABLE genres (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    genre_name VARCHAR(50) NOT NULL
);

-- Movies Table
CREATE TABLE movies (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    genre_id INT,
    price DECIMAL(10,2),
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
);

-- Customers Table
CREATE TABLE customers (
  customer_id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(100),
  email VARCHAR(100)
);

-- Rentals Table
CREATE TABLE rentals (
    rental_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    movie_id INT,
    rental_date DATE,
    return_date DATE,
    due_date DATE,
    rental_type ENUM('rental', 'purchase'),
    amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
);

-- Genres
INSERT INTO genres (genre_name) VALUES 
('Action'), ('Comedy'), ('Drama');

-- Movies
INSERT INTO movies (title, genre_id, price) VALUES 
('Avengers Endgame', 1, 100),
('The Dark Knight', 1, 120),
('Deadpool', 1, 80),
('Hangover', 2, 90),
('Superbad', 2, 85),
('Joker', 3, 110);

INSERT INTO customers (name, email) VALUES
('Arjun', 'arjun@example.com'),
('Sneha', 'sneha@example.com');

-- Rentals
INSERT INTO rentals (customer_id, movie_id, rental_date, return_date, due_date, rental_type, amount) VALUES
(1, 1, '2025-07-01', '2025-07-03', '2025-07-03', 'rental', 100),
(1, 2, '2025-07-02', NULL, '2025-07-04', 'rental', 120),
(2, 4, '2025-07-05', '2025-07-06', '2025-07-06', 'purchase', 90),
(2, 5, '2025-07-06', '2025-07-09', '2025-07-07', 'rental', 85),
(1, 6, '2025-07-08', '2025-07-10', '2025-07-09', 'rental', 110);

SELECT 
    m.title,
    g.genre_name,
    COUNT(r.rental_id) AS total_rentals
FROM rentals r
JOIN movies m ON r.movie_id = m.movie_id
JOIN genres g ON m.genre_id = g.genre_id
WHERE r.rental_type = 'rental'
GROUP BY m.movie_id, m.title, g.genre_name
HAVING (
    SELECT COUNT(*) FROM rentals r2
    JOIN movies m2 ON r2.movie_id = m2.movie_id
    WHERE m2.genre_id = m.genre_id
    AND r2.rental_type = 'rental'
    AND COUNT(r2.rental_id) > COUNT(r.rental_id)
) < 3
ORDER BY g.genre_name, total_rentals DESC;

SELECT * 
FROM movies 
WHERE title LIKE '%dark%';

WITH genre_movie_rentals AS (
  SELECT 
    g.genre_name,
    m.title,
    COUNT(r.rental_id) AS total_rentals,
    RANK() OVER (PARTITION BY g.genre_id ORDER BY COUNT(r.rental_id) DESC) AS rank_in_genre
  FROM rentals r
  JOIN movies m ON r.movie_id = m.movie_id
  JOIN genres g ON m.genre_id = g.genre_id
  WHERE r.rental_type = 'rental'
  GROUP BY g.genre_name, g.genre_id, m.title
)
SELECT *
FROM genre_movie_rentals
WHERE rank_in_genre <= 3
ORDER BY genre_name, total_rentals DESC;

SELECT 
    r.rental_id,
    c.name AS customer_name,
    m.title,
    r.return_date,
    r.due_date,
    CASE
        WHEN r.return_date IS NULL THEN 'Pending'
        WHEN r.return_date > r.due_date THEN 'Late'
        ELSE 'On Time'
    END AS return_status
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
JOIN movies m ON r.movie_id = m.movie_id;

-- Rentals
SELECT 
    r.rental_id,
    c.name AS customer_name,
    m.title,
    r.rental_type,
    r.amount
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
JOIN movies m ON r.movie_id = m.movie_id
WHERE r.rental_type = 'rental'

UNION ALL

-- Purchases
SELECT 
    r.rental_id,
    c.name AS customer_name,
    m.title,
    r.rental_type,
    r.amount
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
JOIN movies m ON r.movie_id = m.movie_id
WHERE r.rental_type = 'purchase';

SELECT 
    r.rental_id,
    c.name AS customer_name,
    c.email,
    m.title AS movie_title,
    r.rental_date,
    r.return_date,
    r.amount
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
JOIN movies m ON r.movie_id = m.movie_id;
