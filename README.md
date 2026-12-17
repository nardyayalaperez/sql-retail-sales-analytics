# Retail Sales Analysis (SQL Server)

Analysis of a bike retailer's sales data to understand which products, countries and customers drive revenue, and where the business is most exposed. The project has two parts: an exploratory data analysis (EDA) of the star schema, and an advanced analysis with window functions, CTEs, segmentation and reusable reporting views.

## Key Findings

- **Revenue is highly concentrated in one category.** Bikes generate **96.46%** of total revenue (28.3M of 29.4M), while Accessories (2.39%) and Clothing (1.16%) together contribute only 3.54%. *Recommendation:* boost cross-selling of Accessories and Clothing to bike buyers. *(see `04_part_to_whole_analysis.sql`)*

- **Two markets drive most of the revenue.** The United States (31.21%) and Australia (30.86%) together account for 62.07% of sales, followed by the United Kingdom (11.55%). *(`07_additional_analysis.sql`)*

- **A small VIP core generates over a third of revenue.** VIP customers are only 8.95% of the base (1,655 of 18,484) but generate 36.70% of revenue, spending on average about 8.6x more than a New customer (~6,510 vs ~758). *Recommendation:* a loyalty program to protect this segment. *(`05_data_segmentation.sql`)*

- **Most customers have a short purchase history.** 79.15% (14,631) are in the New segment (under 12 months between first and last purchase, which includes one-time buyers) and they generate 37.77% of revenue. *Recommendation:* a retention campaign aimed at second purchases. *(`05_data_segmentation.sql`)*

- **165 catalog products have never been sold**, nearly all of them in the Components category, which has no sales at all. Seven products (pedals) have no category assigned (NULL), a data quality issue to fix at the source. Also, 0.77% of revenue has no country assigned ("n/a"). *(see `07_additional_analysis.sql`)*

- The two final views (`gold.report_customers` and `gold.report_products`) group everything into one place so they can be plugged straight into Power BI or Tableau.

### Customer segments

| Segment | Customers | % of customers | Revenue | % of revenue |
|---|---|---|---|---|
| New | 14,631 | 79.15% | 11,087,145 | 37.77% |
| Regular | 2,198 | 11.89% | 7,495,783 | 25.53% |
| VIP | 1,655 | 8.95% | 10,773,322 | 36.70% |

**Segment rules:** VIP = 12+ months between first and last purchase and more than 5,000 in total spending. Regular = 12+ months and 5,000 or less. New = less than 12 months. Thresholds defined to separate long-term high-value buyers (VIP) from lower-spend repeat buyers (Regular) and recent or one-time buyers (New).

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

## Credits
Dataset and base schema from [Data with Baraa](https://www.youtube.com/@DataWithBaraa). I wrote the queries, comments, extra analysis (`07_additional_analysis.sql`), and documentation while working through and extending the project.
