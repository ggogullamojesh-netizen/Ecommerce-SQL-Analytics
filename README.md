# E-Commerce Sales & Customer Analytics

A PostgreSQL portfolio project analysing a practice e-commerce dataset across six related tables. The goal is to answer business questions about sales, customers, products, payments and delivery performance.

## Tools and skills
PostgreSQL, pgAdmin, SQL joins, aggregations, CTEs, CASE, window functions and date functions.

## Dataset
500 customers, 100 products, 2,000 orders, 3,935 order items, 2,000 payments and 1,727 delivery records. This is a practice dataset, not verified company transaction data.

## Business questions
1. Customers by city
2. Cities with at least 20 customers
3. Delivered orders by city
4. Top five cities by revenue
5. Top five products by quantity sold
6. Category performance
7. Monthly revenue
8. Repeat customers
9. High-value customers (spending above 20,000)
10. Customers spending above average
11. Top three products by revenue per category
12. Month-over-month revenue growth
13. Customer segmentation
14. Payment method performance
15. Delivery performance by city
16. Cancellation rate by city

## Key findings
- Delivered revenue: 6,478,621.50 (assumed INR).
- 1,529 of 2,000 orders were delivered (76.45%); 194 were cancelled (9.7%).
- Delhi led city revenue (887,559.30), followed by Jaipur and Ahmedabad.
- Fashion led category revenue (1,706,485.60).

## Methodology
Revenue = quantity × unit price × (1 − discount percentage / 100). Revenue analysis uses delivered orders only. Customer spending analysis excludes customers without delivered orders. Cancellation rate uses all orders. Revenue is discounted merchandise value, not verified cash receipts or profit.

## How to run
1. Create a new empty PostgreSQL database and execute `database_schema.sql`.
2. Import the CSVs from `Dataset/` in schema creation order using CSV header and empty-field NULL settings. Customer signup dates use DD-MM-YYYY; configure DateStyle to ISO, DMY in the import session or convert those dates to ISO before importing.
3. Execute `ecommerce_analysis.sql` one query at a time.

## Validation status
The SQL was reconstructed from the project practice. Headline findings were independently calculated from the CSVs; the reconstructed PostgreSQL queries still require execution in pgAdmin before claiming full SQL validation.
