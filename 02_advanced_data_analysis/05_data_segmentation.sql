/*
===============================================================================
DATA SEGMENTATION ANALYSIS
===============================================================================
Purpose:
    - Group data into meaningful categories based on specific business rules.
    - Understand the correlation between two measures (cost vs. product count,
      and customer lifespan vs. total spending).
SQL Functions Used:
    - CASE: Defines custom segmentation logic.
    - GROUP BY: Groups data into segments.
===============================================================================
*/

-- Segment products into cost ranges and count how many products fall into each segment

WITH product_segments AS (
SELECT
product_key,
product_name,
cost,
CASE WHEN cost < 100 THEN 'Below 100'
     WHEN cost BETWEEN 100 AND 500 THEN '100-500'
     WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
     ELSE 'Above 1000'
END AS cost_range
FROM gold.dim_products)

SELECT 
cost_range,
COUNT(product_key) AS total_products
FROM product_segments
GROUP BY cost_range 
ORDER BY total_products DESC;

/* Most products fall into the lower-to-mid cost ranges ('Below 100' and '100-500'), 
  while high-cost items ('Above 1000') represent a smaller share of the catalog. */

-- Group customers into three segments based on their spending behavior:
-- VIP: at least 12 months of history and spending more than €5,000
-- Regular: at least 12 months of history but spending €5,000 or less
-- New: lifespan less than 12 months

WITH customer_spending AS (
SELECT
c.customer_key,
SUM(f.sales_amount) AS total_spending,
MIN(order_date) AS first_order,
MAX(order_date) AS last_order,
DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON f.customer_key = c.customer_key
GROUP BY c.customer_key)

SELECT
customer_segment,
COUNT(customer_key) AS total_customers
FROM(
    SELECT
    customer_key,
    CASE WHEN lifespan >= 12 and total_spending > 5000 THEN 'VIP'
         WHEN lifespan >= 12 and total_spending <= 5000 THEN 'Regular'
         ELSE 'New'
    END AS customer_segment
    FROM customer_spending )t
GROUP BY customer_segment
ORDER BY total_customers DESC

/*
- The largest group belongs to the 'New' segment (customers with less than 12 months 
  of purchasing history).
- 'Regular' customers represent the second largest group (~2,000 customers), followed 
  closely by a solid base of 'VIP' customers (~1,600+ high-value loyal buyers).
*/
