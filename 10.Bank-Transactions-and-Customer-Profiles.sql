-- Create the database
CREATE DATABASE bank_transaction_system;
USE bank_transaction_system;

-- Customers table
CREATE TABLE customers (
  customer_id INT PRIMARY KEY AUTO_INCREMENT,
  customer_name VARCHAR(100),
  email VARCHAR(100)
);

-- Accounts table
CREATE TABLE accounts (
  account_id INT PRIMARY KEY AUTO_INCREMENT,
  customer_id INT,
  account_type ENUM('Savings', 'Current'),
  balance DECIMAL(12,2),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Transactions table
CREATE TABLE transactions (
  transaction_id INT PRIMARY KEY AUTO_INCREMENT,
  account_id INT,
  transaction_date DATE,
  amount DECIMAL(12,2),
  type ENUM('Deposit', 'Withdrawal'),
  FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

-- Customers
INSERT INTO customers (customer_name, email) VALUES
('Arun Krishnan', 'arun@gmail.com'),
('Sonia Mehta', 'sonia@yahoo.com'),
('Farhan Ali', 'farhan@outlook.com'),
('Geeta Menon', 'geeta@gmail.com');

-- Accounts
INSERT INTO accounts (customer_id, account_type, balance) VALUES
(1, 'Savings', 50000),
(2, 'Current', 120000),
(3, 'Savings', 0),           -- No transactions
(4, 'Current', 25000);

-- Transactions
INSERT INTO transactions (account_id, transaction_date, amount, type) VALUES
(1, '2025-07-01', 20000, 'Deposit'),
(1, '2025-07-10', 5000, 'Withdrawal'),
(2, '2025-07-03', 70000, 'Deposit'),
(2, '2025-07-20', 20000, 'Withdrawal'),
(4, '2025-07-05', 15000, 'Deposit'),
(4, '2025-07-29', 5000, 'Withdrawal');

SELECT a.account_id, c.customer_name, a.account_type
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_id IS NULL;

SELECT 
  c.customer_name,
  c.email,
  a.account_type,
  a.balance
FROM accounts a
INNER JOIN customers c ON a.customer_id = c.customer_id;

SELECT 
  c.customer_name,
  SUM(t.amount) AS total_deposit
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE t.type = 'Deposit'
GROUP BY c.customer_name;

SELECT 
  c.customer_name,
  a.account_type,
  a.balance,
  CASE
    WHEN a.balance >= 100000 THEN 'Low Risk'
    WHEN a.balance >= 50000 THEN 'Medium Risk'
    ELSE 'High Risk'
  END AS risk_level
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id;

SELECT 
  t.transaction_date,
  SUM(CASE WHEN t.type = 'Deposit' THEN t.amount ELSE -t.amount END) AS net_change
FROM transactions t
GROUP BY t.transaction_date
ORDER BY t.transaction_date;

-- Savings
SELECT 
  c.customer_name,
  a.account_type,
  t.transaction_date,
  t.amount,
  t.type
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE a.account_type = 'Savings'

UNION ALL

-- Current
SELECT 
  c.customer_name,
  a.account_type,
  t.transaction_date,
  t.amount,
  t.type
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
WHERE a.account_type = 'Current';

