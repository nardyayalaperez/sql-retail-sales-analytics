/*
===============================================================================
Ranking Analysis
===============================================================================
Goal:
- Order dimensions (products, subcategories, and customers) based on revenue and order volume.
- Identify top performers and laggards using both TOP clauses and Window Functions.

Tables used:
- gold.fact_sales
- gold.dim_products
- gold.dim_customers
===============================================================================
*/

-- Which 5 products generate the highest revenue?
SELECT TOP 5
p.product_name,
SUM(f.sales_amount) AS total_revenues
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_products AS p
ON p.product_key = f.product_key
GROUP BY p.product_name
ORDER BY total_revenues DESC;

-- Result: Mountain-200 Black- 46 ($1,373,454) | Mountain-200 Black- 42 ($1,363,128) | Mountain-200 Silver- 38 ($1,339,394) | Mountain-200 Silver- 46 ($1,301,029) | Mountain-200 Black- 38 ($1,294,854).
-- The Mountain-200 bike series completely dominates top-line product revenue, accounting for all five highest-performing SKUs.

-- What are the 5 worst-performing products in term of sales?
SELECT TOP 5
p.product_name,
SUM(f.sales_amount) AS total_revenues
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_products AS p
ON p.product_key = f.product_key
GROUP BY p.product_name
ORDER BY total_revenues ASC;

-- Low-ticket accessories and consumables generate the lowest revenue, led by Racing Socks- L ($2,430) and Racing Socks- M ($2,682).

-- Which 5 subcategories generate the highest revenue?
SELECT TOP 5
p.subcategory,
SUM(f.sales_amount) AS total_revenues
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_products AS p
ON p.product_key = f.product_key
GROUP BY p.subcategory
ORDER BY total_revenues DESC;

-- Result: Road Bikes ($14,519,438), Mountain Bikes ($9,952,254), and Touring Bikes ($3,844,580) lead revenue by a wide margin over Tires and Tubes ($244,634) and Helmets ($225,435).

-- What are the 5 worst-performing subcategories in term of sales?
SELECT TOP 5
p.subcategory,
SUM(f.sales_amount) AS total_revenues
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_products AS p
ON p.product_key = f.product_key
GROUP BY p.subcategory
ORDER BY total_revenues ASC;

-- Result: Low-price apparel and maintenance items generate the least revenue, led by Socks ($5,112), Cleaners ($7,272), Caps ($19,710), Gloves ($34,320), and Vests ($36,160).

-- Top 5 revenue-generating products using Window Functions (alternative to TOP)
SELECT *
FROM (
	SELECT
	p.product_name,
	SUM(f.sales_amount) AS total_revenues,
	ROW_NUMBER() OVER (ORDER BY SUM(f.sales_amount)DESC) AS rank_products
	FROM gold.fact_sales AS f
	LEFT JOIN gold.dim_products AS p
	ON p.product_key = f.product_key
	GROUP BY p.product_name)t
WHERE rank_products <= 5;

-- Find the top-10 customers who have generated the highest revenue

SELECT TOP 10
c.customer_key,
c.first_name,
c.last_name,
SUM(f.sales_amount) AS total_revenue
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_customers AS c
ON c.customer_key = f.customer_key
GROUP BY
c.customer_key,
c.first_name,
c.last_name
ORDER BY total_revenue DESC;

-- Result: Kaitlyn Henderson and Nichole Nara tie for the top spot ($13,294 each), with all top 10 customers generating tightly clustered revenues between $12,914 and $13,294.

-- The 3 customers with the fewest orders placed
SELECT TOP 3
c.customer_key,
c.first_name,
c.last_name,
COUNT(DISTINCT order_number) AS total_orders
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_customers AS c
ON c.customer_key = f.customer_key
GROUP BY
c.customer_key,
c.first_name,
c.last_name
ORDER BY total_orders ASC;

-- Result: Chloe Young, Wyatt Hill, and Jordan King each placed only 1 order (tied among single-purchase customers).