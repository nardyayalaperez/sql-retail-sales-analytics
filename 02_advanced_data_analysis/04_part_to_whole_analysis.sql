/*
===============================================================================
PART-TO-WHOLE ANALYSIS (Proportional Contribution)
===============================================================================
Purpose:
    - Analyze how an individual category performs compared to the overall business.
    - Identify which product categories have the greatest impact on total revenue.

SQL Functions Used:
    - SUM(): Aggregates values per category.
    - Window Functions: SUM() OVER() for the overall total.
===============================================================================
*/

-- Which categories contribute the most to overall sales?
WITH category_sales AS (
SELECT 
category,
SUM(sales_amount) AS total_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p 
ON p.product_key = f.product_key
GROUP BY category)

SELECT
category,
total_sales,
SUM(total_sales) OVER () AS overall_sales,
CONCAT(ROUND((CAST (total_sales AS FLOAT) / SUM(total_sales) OVER ())* 100, 2), '%') AS percentage_of_total
FROM category_sales
ORDER BY total_sales DESC;

/*
Key Insights & Business Implications:
- High Revenue Concentration: 'Bikes' is by far the top-performing category, generating 
  the vast majority of total revenue, while 'Accessories' and 'Clothing' contribute minimally.
- Business Risk: Over-reliance on a single category creates vulnerability—if bike demand 
  drops, the entire business is at risk. Leadership should evaluate whether to sunset 
  underperforming categories or actively boost cross-selling and revenue in Accessories/Clothing.
*/

