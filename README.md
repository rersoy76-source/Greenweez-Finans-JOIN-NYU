# Greenweez Finans – JOIN - NYU

[View the BigQuery SQL script](Greenweez-Finans-JOIN-NYU.sql)

How much revenue remains after product, shipping and logistics costs? This analysis combines sales, product and shipping records to measure daily profitability.

## Findings

On September 26, 2021, Greenweez earned more operating profit than on September 28. September 28, however, retained **3.77 percentage points more** of each unit of revenue after the costs included in this analysis.

| Date | Orders | Revenue | Average basket | Operating profit | Operating margin |
|---|---:|---:|---:|---:|---:|
| 2021-09-26 | 1,284 | 100,436.73 | 78.22 | 17,891.80 | 17.81% |
| 2021-09-28 | 840 | 61,899.11 | 73.69 | 13,360.69 | 21.58% |

The sales-to-product LEFT JOIN and INNER JOIN each returned 1,375,630 rows. The RIGHT JOIN returned two additional product records. Products 203072 and 203074 had no matching sales in the dataset.

## From sales lines to daily KPIs

1. Join sales to products on `products_id`. Multiply quantity by unit purchase price to calculate purchase cost.
2. Aggregate sales lines by order and date before joining shipping on `orders_id`. This counts shipping costs once per order, even when an order contains several products.
3. Group orders by date. Divide revenue by the number of distinct orders to calculate average basket value.

Gross profit equals revenue less purchase cost. The project's operating profit adds shipping fees to gross profit and deducts shipping and logistics costs. Both margin percentages use sales revenue as the denominator.

## Running the analysis

Use GoogleSQL in BigQuery with an EU dataset and access to the course source tables. Replace the destination project ID with your own. Review section 1 before running it because it changes the dataset's default expiration settings.

Run the sections in order. The key and missing-value checks should return zero rows. Existing tables are reused by `CREATE TABLE IF NOT EXISTS`, so rerunning the script does not refresh them. Sections 18 and 19 display the latest ten reporting dates.

## Author

Rıza Ersoy · NYU Stern MSBAi preparation portfolio · Based on a Workintech Data Analytics exercise.
