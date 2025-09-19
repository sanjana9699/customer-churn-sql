CREATE DATABASE churn_db;
USE churn_db;

DROP TABLE IF EXISTS support_tickets;
DROP TABLE IF EXISTS logins;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS customers;
SET sql_notes = 0;
-- Your DROP TABLE IF EXISTS statements here
SET sql_notes = 1;

-- create tables

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    signup_date DATE NOT NULL,
    cancel_date DATE NULL,
    status ENUM('active', 'canceled') NOT NULL,
    gender ENUM('M', 'F') NULL,
    age INT NULL,
    region VARCHAR(50) NULL
) ENGINE=InnoDB;

CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    transaction_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE logins (
    login_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    login_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE support_tickets (
    ticket_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    created_at DATE,
    resolved_at DATE,
    category VARCHAR(50),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

-- insert values 

INSERT INTO customers (customer_id, signup_date, cancel_date, status, gender, age, region) VALUES
(1, '2023-01-10', '2023-06-15', 'canceled', 'F', 28, 'North'),
(2, '2023-02-05', NULL, 'active', 'M', 34, 'South'),
(3, '2023-01-20', '2023-03-10', 'canceled', 'F', 45, 'East'),
(4, '2023-04-01', NULL, 'active', 'M', 23, 'West'),
(5, '2023-03-15', '2023-07-01', 'canceled', 'F', 37, 'North');


INSERT INTO transactions (customer_id, transaction_date, amount) VALUES
(1, '2023-01-15', 100.00),
(1, '2023-05-10', 50.00),
(2, '2023-02-10', 200.00),
(2, '2023-03-20', 150.00),
(3, '2023-02-01', 80.00),
(3, '2023-03-05', 70.00),
(4, '2023-04-10', 300.00),
(5, '2023-03-20', 120.00),
(5, '2023-06-15', 130.00);

-- Insert sample logins

INSERT INTO logins (customer_id, login_date) VALUES
(1, '2023-01-12'),
(1, '2023-06-10'),
(2, '2023-02-06'),
(2, '2023-05-01'),
(3, '2023-02-15'),
(3, '2023-03-09'),
(4, '2023-04-05'),
(5, '2023-03-18'),
(5, '2023-06-30');

INSERT INTO support_tickets (customer_id, created_at, resolved_at, category) VALUES
(1, '2023-05-05', '2023-05-07', 'billing'),
(1, '2023-06-01', '2023-06-02', 'technical'),
(3, '2023-02-28', '2023-03-01', 'billing'),
(5, '2023-06-25', NULL, 'technical');

-- List all customers who have canceled their subscription
SELECT 
    customer_id,
    signup_date,
    cancel_date,
    status
FROM customers
WHERE status = 'canceled';

--Calculate overall churn rate (percentage of customers who canceled)
SELECT 
    COUNT(CASE WHEN status = 'canceled' THEN 1 END) * 1.0 / COUNT(*) AS churn_rate
FROM customers;

--Count number of customers who churned each month

SELECT 
    DATE_TRUNC('month', cancel_date) AS cancel_month,
    COUNT(*) AS churned_customers
FROM customers
WHERE cancel_date IS NOT NULL
GROUP BY 1
ORDER BY 1;


-- Calculate number of active days for each churned customer
SELECT 
    customer_id,
    cancel_date - signup_date AS days_active
FROM customers
WHERE status = 'canceled';

-- Average spending amount grouped by customer status
SELECT 
    c.status,
    AVG(t.amount) AS avg_spend
FROM customers c
JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.status;

-- Count logins made by customers before they churned
SELECT 
    c.customer_id,
    COUNT(l.login_id) AS login_count
FROM customers c
JOIN logins l ON c.customer_id = l.customer_id
WHERE c.status = 'canceled'
  AND l.login_date < c.cancel_date
GROUP BY c.customer_id;

-- Count support tickets created by customers before they churned

SELECT 
    c.customer_id,
    COUNT(s.ticket_id) AS tickets_before_churn
FROM customers c
JOIN support_tickets s ON c.customer_id = s.customer_id
WHERE c.status = 'canceled'
  AND s.created_at < c.cancel_date
GROUP BY c.customer_id;

-- Cohort Analysis: Churn Rate by Signup Month
SELECT 
  DATE_FORMAT(signup_date, '%Y-%m') AS cohort_month,
  COUNT(*) AS users_signed_up,
  SUM(CASE WHEN status = 'canceled' THEN 1 ELSE 0 END) AS churned_users,
  ROUND(SUM(CASE WHEN status = 'canceled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate
FROM customers
GROUP BY cohort_month
ORDER BY cohort_month;


-- Customer Lifetime Value (LTV): Total amount spent by each customer
SELECT 
  c.customer_id,
  SUM(t.amount) AS total_spend
FROM customers c
JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id
ORDER BY total_spend DESC;



-- Average Time to Churn (for churned customers)
SELECT 
  AVG(DATEDIFF(cancel_date, signup_date)) AS avg_days_to_churn
FROM customers
WHERE status = 'canceled';


-- Check for invalid cancel dates (before signup)
SELECT * FROM customers WHERE cancel_date < signup_date;

-- Optional: Add indexes to improve performance
CREATE INDEX idx_customer_status ON customers(status);
CREATE INDEX idx_transaction_date ON transactions(transaction_date);

