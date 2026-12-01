[README_eda_project.md](https://github.com/user-attachments/files/35695420/README_eda_project.md)
# EDA Project: Sales Data Exploration (MySQL)

Exploratory data analysis of a sales dataset in SQL (MySQL 8), from basic exploration to a customer report.

## Dataset

Star schema with three tables:

| Table | Rows | Columns | Description |
|---|---|---|---|
| `fact_sales` | 60,398 | 9 | One row per order line |
| `dim_customers` | 18,484 | 10 | Customer details (country, gender, birthdate) |
| `dim_products` | 295 | 11 | Product details (category, subcategory, cost) |

Data quality: 19 order lines have no `order_date`, 17 customers have no `birthdate`, and 7 products have no category. Missing dates are set to `NULL` and excluded from time-based analysis.

## Analysis covered

- **Exploration:** dimensions, date range, measures, key metrics report
- **Magnitude and ranking:** customers, products and revenue by country, gender and category; top and bottom products and customers
- **Over time:** monthly sales, customers and quantity
- **Cumulative:** running total and running average of yearly sales
- **Performance:** yearly sales per product compared to the previous year and to the product average
- **Part-to-whole:** each category's share of total sales
- **Segmentation:** products by cost range, customers into VIP, regular and new
- **Customer report:** orders, sales, lifespan, recency, segment and average order value per customer

## Key results

| Measure | Value |
|---|---|
| Total sales | 29,356,250 |
| Quantity sold | 60,423 |
| Orders | 27,659 |
| Average price | 486 |
| Order dates | 2010-12-29 to 2014-01-28 |
| Products sold (out of 295) | 130 |

- **Category share:** Bikes make up 96.5% of sales, followed by Accessories and Clothing.
- **Top countries by revenue:** United States (9.16M) and Australia (9.06M).
- **Top 5 products by revenue:** all Mountain-200 models.

## Skills used

Joins, CTEs, subqueries, window functions (`ROW_NUMBER`, `LAG`, `SUM/AVG OVER`), `CASE WHEN` segmentation, date functions (`TIMESTAMPDIFF`), `UNION ALL`.

## Files

- `eda_project.sql`: database setup, then all queries in order

## How to run

1. Use MySQL 8 or later.
2. Run the setup block at the top once (it is commented out in the file). Change the CSV paths in `LOAD DATA` first.
3. Run the queries one by one.
