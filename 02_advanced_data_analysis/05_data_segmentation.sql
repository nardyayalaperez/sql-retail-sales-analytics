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
  while high-cost items ('Above 1000') represent a smaller share of the catalog. 

-- Group customers into three segments based on their spending behavior:

*VIP: at least 12 months of history and spending more than €5,000
*Regular: at least 12 months of history but spending €5,000 or less
*New: lifespan less than 12 months */

WITH customer_spending AS (
SELECT
c.customer_key,
SUM(f.sales_amount) AS total_spending,
DATEDIFF(MONTH, MIN(f.order_date), MAX(f.order_date)) AS lifespan
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON f.customer_key = c.customer_key
GROUP BY c.customer_key
),
segmented AS (
SELECT
customer_key,
total_spending,
CASE WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP'
     WHEN lifespan >= 12 AND total_spending <= 5000 THEN 'Regular'
     ELSE 'New'
END AS customer_segment
FROM customer_spending
)
SELECT
customer_segment,
COUNT(*) AS total_customers,
CONCAT(CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)), '%') AS pct_customers,
SUM(total_spending) AS segment_revenue,
CONCAT(CAST(SUM(total_spending) * 100.0 / SUM(SUM(total_spending)) OVER () AS DECIMAL(5,2)), '%') AS pct_revenue
FROM segmented
GROUP BY customer_segment
ORDER BY total_customers DESC;

/*
- Customers by segment (18,484 in total):
    New:     14,631 customers (79.15%) -> 11,087,145 in revenue (37.77%)
    Regular:  2,198 customers (11.89%) ->  7,495,783 in revenue (25.53%)
    VIP:      1,655 customers  (8.95%) -> 10,773,322 in revenue (36.70%)
- 'New' is by far the largest group (less than 12 months between first and last
  purchase; this includes one-time buyers).
- VIP customers are under 9% of the base but generate over a third of revenue.
  On average a VIP spends about 8.6x more than a New customer (~6,510 vs ~758).
- Business implication: protect the VIP core with a loyalty program, and run a
  retention campaign to turn New customers into repeat buyers.
*/
