/*
===============================================================================
Database Exploration
===============================================================================
Goal:
- Understand which tables exist and what information each one contains.

Key findings:
- 3 tables in the gold schema: 2 dimensions (customers, products) and 1 fact (sales).

Tables used:
- INFORMATION_SCHEMA.TABLES
- INFORMATION_SCHEMA.COLUMNS
===============================================================================
*/

-- Explore all objects in the database
SELECT
  TABLE_CATALOG,
  TABLE_SCHEMA,
  TABLE_NAME,
  TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES;
  
-- The gold schema contains 3 tables: dim_customers, dim_products and fact_sales.
-- This is a star schema: fact_sales stores the transactions and connects to
-- customers and products through customer_key and product_key.

  
-- Explore all columns of a table
SELECT 
  COLUMN_NAME,
  DATA_TYPE,
  IS_NULLABLE,
  CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'dim_customers';

-- dim_customers contains customer details such as country, gender,
-- marital status and birthdate, which will be used to segment customers.
