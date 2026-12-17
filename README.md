# Retail Sales Analysis (SQL Server)

This project is split into two parts: first, an **exploratory data analysis (EDA)** to understand the retail star schema and core business metrics, second, a **more advanced analysis** using window functions, CTEs, segmentation, and reusable reporting views.

## Part 1: Exploratory Data Analysis (EDA)
Questions I wanted to answer first to understand the data:
- What tables, columns, countries, and product categories are available?
- What is the date range of the sales and the age range of customers?
- What are the main business numbers (total sales, orders, customers, products)?
- Which countries, categories, products, and customers perform best and worst?
- Are there products in the catalog that have never been sold?

## Part 2: Advanced Analytics & Reporting
Once I understood the data, I moved on to deeper analysis and BI-ready views:
- How do sales and customer counts change over time (monthly, yearly, and cumulative)?
- How is each product performing compared to its historical average and the previous year?
- How much does each category contribute to total revenue (part-to-whole)?
- How are products distributed by cost range, and customers by spending tier (VIP, Regular, New)?
- How can I consolidate customer and product KPIs (recency, AOV, monthly spend) into reusable SQL views?

## Dataset
A retail sales database modeled as a star schema (`gold` schema):

| Table | Type | Description |
| :--- | :--- | :--- |
| `gold.fact_sales` | Fact | One row per order line: dates, quantity, price, sales amount |
| `gold.dim_customers` | Dimension | Customer info: country, gender, marital status, birthdate |
| `gold.dim_products` | Dimension | Product info: category, subcategory, cost |

## Project Structure

```text
sql-retail-sales-analytics/
├── 01_exploratory_data_analysis/
│   ├── 01_database_exploration.sql     -- tables and columns available
│   ├── 02_dimensions_exploration.sql   -- countries, categories, subcategories
│   ├── 03_date_exploration.sql         -- date range and customer ages
│   ├── 04_measures_exploration.sql     -- key business metrics report
│   ├── 05_magnitude_analysis.sql       -- totals by country, gender, category
│   ├── 06_ranking_analysis.sql         -- top and bottom products and customers
│   └── 07_additional_analysis.sql      -- my own queries: revenue by country, unsold products, revenue share, profit margin
├── 02_advanced_data_analysis/
│   ├── 01_change_over_time.sql         -- monthly and yearly sales trends
│   ├── 02_cumulative_analysis.sql      -- running totals and moving averages
│   ├── 03_performance_analysis.sql     -- product performance vs. average and previous year
│   ├── 04_part_to_whole_analysis.sql   -- category share of total revenue
│   ├── 05_data_segmentation.sql        -- product cost ranges and customer tiers (VIP, Regular, New)
│   ├── 06_customer_report.sql          -- view: gold.report_customers
│   └── 07_products_report.sql          -- view: gold.report_products
├── LICENSE
└── README.md

```
## SQL used in this project

- Aggregations (`SUM`, `COUNT`, `AVG`, `MIN`, `MAX`), `GROUP BY`, `ORDER BY`, `DISTINCT`, `TOP`
- `LEFT JOIN` between fact and dimension tables, `UNION ALL` for the summary report
- Date functions (`DATEDIFF`, `GETDATE`)
- Window functions (`ROW_NUMBER`, `SUM() OVER()`) and subqueries
- Layered CTEs to separate data prep, aggregations, and final KPI calculations
- `NULLIF`, `CASE WHEN`, and `CAST(... AS FLOAT)` to avoid division-by-zero and integer division issues
- Views (`DROP VIEW` / `CREATE VIEW`) so the final customer and product reports can be reused directly


## Notes & Findings

- **Bikes** and the **United States** are the main revenue drivers across the catalog and regions
- Most customers are in the **New** group (<12 months of purchase history), followed by **Regular** and a smaller core of **VIP** buyers (over 5,000 in sales and 12+ months active).
- Most products fall into the lower-to-mid cost ranges (`Below 100` and `100–500`), while expensive items (`Above 1,000`) are a much smaller part of the catalog.
- The two final views (`gold.report_customers` and `gold.report_products`) group everything into one place so they can be plugged straight into Power BI or Tableau.

## How to run it
Download the dataset from Data with Baraa's SQL Data Analytics project, load it into SQL Server, and run the scripts in `01_exploratory_data_analysis/` and `02_advanced_data_analysis/` in order.

## Credits
Dataset and base schema from [Data with Baraa](https://www.youtube.com/@DataWithBaraa). I wrote the queries, comments, extra analysis (`07_additional_analysis.sql`), and documentation while working through and extending the project.
