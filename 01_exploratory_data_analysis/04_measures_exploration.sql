/*
===============================================================================
Measures Exploration (Key Business Metrics)
===============================================================================
Goal:
- Calculate core business KPIs (Total Sales, Quantity Sold, Average Price, Total Orders, Products, and Customers).
- Validate data granularity and check for duplicate records across fact and dimension tables.

Tables used:
- gold.fact_sales
- gold.dim_products
- gold.dim_customers
===============================================================================
*/

-- Find the Total Sales
SELECT SUM(sales_amount) AS total_sales FROM gold.fact_sales;

-- Find how many items are sold
SELECT SUM(quantity) AS total_quantity FROM gold.fact_sales;

-- The business sold about 60,000 items, generating about 29.4M in sales.

-- Find the average selling price
SELECT AVG(price) AS avg_price FROM gold.fact_sales;

-- The average price is 486: the business sells high-value items.

-- Find the total number of orders
SELECT COUNT(order_number) AS total_orders FROM gold.fact_sales;
SELECT COUNT(DISTINCT order_number) AS total_orders FROM gold.fact_sales;

-- 60,398 total rows vs. 27,659 unique orders (~2.18 items per order).
-- Using DISTINCT is required because fact_sales is at the order-line level.

SELECT TOP 10 * FROM gold.fact_sales;
-- Inspect sample rows to verify multi-item orders (e.g., order 'SO54496' appears 3 times for 3 different products)

-- Find the total number of products
SELECT COUNT(product_key) AS total_products FROM gold.dim_products;
SELECT COUNT(DISTINCT product_key) AS total_products FROM gold.dim_products;
-- 295 products in both queries (no duplicate product keys found)

-- Find the total number of customers
SELECT COUNT(customer_key) AS total_customers FROM gold.dim_customers;

-- 18,484 registered customers.
-- Note: A customer might be registered without having placed any orders yet, so we verify active buyers in the sales table.

SELECT COUNT(DISTINCT customer_key) AS total_customers FROM gold.fact_sales;

-- 18,484 in both queries. All registered customers have placed at least one order.

 -- Generate a Report that shows all key metrics of the business
SELECT 'Total Sales' as measure_name, SUM(sales_amount) AS measure_value FROM gold.fact_sales
UNION ALL 
SELECT 'Total Quantity' as measure_name, SUM(quantity) AS measure_value FROM gold.fact_sales
UNION ALL
SELECT 'Average Price', AVG(price) FROM gold.fact_sales
UNION ALL
SELECT 'Total Orders', COUNT(DISTINCT order_number) FROM gold.fact_sales
UNION ALL
SELECT 'Total Products', COUNT(DISTINCT product_name) FROM gold.dim_products
UNION ALL
SELECT 'Total Customers', COUNT(customer_key) FROM gold.dim_customers;

-- Total Sales: $29,356,250 | Total Quantity: 60,423 | Average Price: $486 | Total Orders: 27,659 | Total Products: 295 | Total Customers: 18,484.

