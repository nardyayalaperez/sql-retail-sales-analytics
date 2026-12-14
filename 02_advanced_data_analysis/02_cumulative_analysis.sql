/*
===============================================================================
Cumulative Analysis
===============================================================================
Purpose:
    - Calculate running totals and moving averages over time to track annual
      pacing and long-term business growth.

SQL Functions Used:
    - Window Functions: SUM() OVER(), AVG() OVER()
    - Date Functions: DATETRUNC(), YEAR()
===============================================================================
*/

-- Calculate the total sales per month and the running total that restarts every year
SELECT
order_date,
total_sales,
SUM(total_sales) OVER (PARTITION BY YEAR(order_date) ORDER BY order_date) AS running_total_sales
FROM
(
SELECT
DATETRUNC(MONTH, order_date) AS order_date,
SUM(sales_amount) AS total_sales
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(MONTH, order_date)
) t;

-- Results show yearly cumulative sales resetting every January—reaching $7,075,088 in 2011, $5,842,231 in 2012, and $16,344,878 in 2013.

-- Calculate the total sales per year, running total over time, and moving average price
SELECT
order_date,
total_sales,
SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales,
AVG(avg_price) OVER (ORDER BY order_date)   AS moving_average_price
FROM
(
SELECT
DATETRUNC(YEAR, order_date) AS order_date,
SUM(sales_amount) AS total_sales,
AVG(price) AS avg_price
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(YEAR, order_date)
) t;

-- Cumulative revenue reaches $29,351,258 by 2014, while the moving average unit price trends downward as lower-priced 
-- accessories join the catalog in 2012–2013.