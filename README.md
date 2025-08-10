E-Commerce Sales & Analytics (SQL Project)

This project simulates a small-scale e-commerce platform database and provides business analytics using SQL queries.  
It covers realistic scenarios like customer orders, payments, stock tracking, and returns.
## Features
- Relational database with customers, products, orders, order_items, payments, stock, and returns tables.
- Realistic sample data (not random AI patterns).
- Queries that answer real-world business questions:
  - Top-selling products
  - Monthly sales trends
  - Customer lifetime value
  - Low stock alerts
  - Return rates
  - Payment method distribution

## Tech Used
- **MySQL** 
- SQL concepts used:
  - Joins (INNER, LEFT)
  - Aggregate functions (`SUM`, `COUNT`, `AVG`)
  - Window functions (`RANK()`)
  - Grouping & filtering (`GROUP BY`, `HAVING`)
  - Conditional aggregations (`CASE`)
  - Views

## Database Schema
**Tables:**
- `customers` — customer details
- `products` — product catalog with pricing
- `orders` — order info linked to customers
- `order_items` — order line items
- `payments` — payment status and amounts
- `stock` — inventory tracking
- `returns` — return records with reason
