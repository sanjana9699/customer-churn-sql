# 📊 Customer Churn Analysis using SQL

This project simulates a real-world churn dataset and analyzes customer behavior, churn patterns, lifetime value, and support history using SQL.

---

## 🧠 Project Objectives

- Understand customer churn trends
- Analyze user activity and behavior before churn
- Perform cohort analysis based on signup month
- Calculate Customer Lifetime Value (LTV)
- Analyze impact of logins and support tickets on churn

---

## 🗃️ Database Schema

The database `churn_db` contains the following tables:

### `customers`

| Column       | Type            | Description                 |
|--------------|------------------|-----------------------------|
| customer_id  | INT (PK)         | Unique customer ID          |
| signup_date  | DATE             | Signup date                 |
| cancel_date  | DATE (nullable)  | Cancelation date            |
| status       | ENUM             | 'active' or 'canceled'      |
| gender       | ENUM             | 'M' or 'F'                  |
| age          | INT              | Customer age                |
| region       | VARCHAR(50)      | Customer region             |

### `transactions`

| Column           | Type            |
|------------------|-----------------|
| transaction_id   | INT (PK, Auto)  |
| customer_id      | INT (FK)        |
| transaction_date | DATE            |
| amount           | DECIMAL(10,2)   |

### `logins`

| Column       | Type            |
|--------------|-----------------|
| login_id     | INT (PK, Auto)  |
| customer_id  | INT (FK)        |
| login_date   | DATE            |

### `support_tickets`

| Column      | Type            |
|-------------|-----------------|
| ticket_id   | INT (PK, Auto)  |
| customer_id | INT (FK)        |
| created_at  | DATE            |
| resolved_at | DATE            |
| category    | VARCHAR(50)     |

---

## 📌 Key SQL Analyses Included

- ✅ Churn Rate Calculation
- ✅ Monthly Churn Trend
- ✅ Average Days Until Churn
- ✅ Cohort Churn Rate (by signup month)
- ✅ Customer Lifetime Value (LTV)
- ✅ Pre-Churn Logins & Support Tickets
- ✅ Invalid cancel date checks
- ✅ Indexes for performance optimization

---

## 📂 Project Structure

```plaintext
customer-churn-sql/
│
├── project/
│   └── churn_analysis.sql       # All SQL schema and queries
│
└── docs/
    └── README.md                # Project overview and documentation
