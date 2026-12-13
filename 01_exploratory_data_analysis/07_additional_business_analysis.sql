/*
===============================================================================
Additional Business & Profitability Analysis
===============================================================================
Goal:
- Evaluate geographic revenue distribution and unsold catalog inventory.
- Calculate category revenue share (part-to-whole) and net profit margins.

Tables used:
- gold.fact_sales
- gold.dim_customers
- gold.dim_products
===============================================================================
*/

-- Total revenue by country
SELECT
c.country,
SUM(f.sales_amount) AS total_revenue
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_customers AS c
ON c.customer_key = f.customer_key
GROUP BY c.country
ORDER BY total_revenue DESC

-- United States ($9,162,327) and Australia ($9,060,172) dominate global sales, followed at a distance by the UK ($3,391,376), 
-- Germany ($2,894,066), France ($2,643,751), Canada ($1,977,738), and unassigned records ($226,820).

-- Products that have never been sold
SELECT
p.product_key,
p.product_name,
p.category
FROM gold.dim_products AS p
LEFT JOIN gold.fact_sales AS f
ON f.product_key = p.product_key
WHERE f.product_key IS NULL

-- Result: 165 catalog products have zero recorded sales—overwhelmingly within the Components category (frames, wheels, forks, handlebars), plus 7 uncategorized pedal SKUs (NULL), 
-- confirming a B2C focus on complete bikes and accessories rather than spare parts.


-- Percentage of total revenue by category
SELECT
p.category,
SUM(f.sales_amount) AS total_revenue,
SUM(f.sales_amount) * 100.0 / SUM(SUM(f.sales_amount)) OVER () AS pct_of_total
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_products AS p
ON p.product_key = f.product_key
GROUP BY p.category
ORDER BY total_revenue DESC

-- Bikes account for 96.46% ($28,316,272) of total revenue, while Accessories represent 2.39% ($700,262) and Clothing 1.16% ($339,716).

-- What is the profit and margin of each category?
SELECT
p.category,
SUM(f.sales_amount) AS total_revenue,
SUM(f.quantity * p.cost) AS total_cost,
SUM(f.sales_amount) - SUM(f.quantity * p.cost) AS total_profit,
(SUM(f.sales_amount) - SUM(f.quantity * p.cost)) * 100.0 / SUM(f.sales_amount) AS margin_pct
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_products AS p
ON p.product_key = f.product_key
GROUP BY p.category
ORDER BY total_profit DESC
-- Bikes generate the highest total profit, whereas Accessories achieve the highest profit margin (62.76%, $439,510 profit), followed by Clothing (40.23%, $136,682 profit).