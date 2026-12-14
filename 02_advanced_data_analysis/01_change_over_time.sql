/*
===============================================================================
Change-Over-Time Analysis (Trends & Seasonality)
===============================================================================
Purpose:
    - Track how core business metrics (revenue, customer count, units sold)
      evolve across years and months.
    - Identify seasonal peaks and troughs to support inventory and campaign planning.

SQL Functions Used:
    - Date Functions: YEAR(), MONTH(), DATETRUNC(), FORMAT()
    - Aggregate Functions: SUM(), COUNT()
===============================================================================
*/

-- Yearly and monthly sales breakdown
SELECT 
YEAR (order_date) AS order_year,
MONTH (order_date) AS order_month,
SUM (sales_amount) AS total_sales,
COUNT(DISTINCT customer_key) AS total_customers,
SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR (order_date), MONTH (order_date)
ORDER BY YEAR (order_date), MONTH (order_date);

-- 2013 was the peak year ($16,344,878), while 2014 shows partial data ($45,642). 
-- December is consistently the strongest month and February the weakest.

-- Monthly trend using DATETRUNC
SELECT 
DATETRUNC(MONTH, order_date) AS order_date,
SUM(sales_amount) AS total_sales,
COUNT(DISTINCT customer_key) AS total_customers,
SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(MONTH, order_date)
ORDER BY DATETRUNC(MONTH, order_date);

-- Returns one chronological row per month from 2010-12-01 to 2014-01-01.

-- Monthly trend using FORMAT
SELECT 
FORMAT(order_date, 'yyyy-MMM') AS order_date,
SUM(sales_amount) AS total_sales,
COUNT(DISTINCT customer_key) AS total_customers,
SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY FORMAT(order_date, 'yyyy-MMM')
ORDER BY FORMAT(order_date, 'yyyy-MMM');
