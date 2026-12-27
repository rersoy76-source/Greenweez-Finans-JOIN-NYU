-- =====================================================
-- Greenweez Finans – JOIN - NYU
-- Author: Rıza Ersoy
-- Google BigQuery SQL
-- =====================================================


-- 1. DATASET CONFIGURATION

ALTER SCHEMA `confident-coder-476807-t1.course16`
SET OPTIONS (
    default_table_expiration_days = 59,
    default_partition_expiration_days = 59
);


-- 2. CREATE PRODUCT TABLE

CREATE TABLE IF NOT EXISTS
`confident-coder-476807-t1.course16.gwz_product`
AS
SELECT *
FROM `data-analytics-469406.course16.gwz_product`;


-- 3. CREATE SALES TABLE

CREATE TABLE IF NOT EXISTS
`confident-coder-476807-t1.course16.gwz_sales`
AS
SELECT *
FROM `data-analytics-469406.course16.gwz_sales`;


-- 4. CREATE SHIPPING TABLE

CREATE TABLE IF NOT EXISTS
`confident-coder-476807-t1.course16.gwz_ship`
AS
SELECT *
FROM `data-analytics-469406.course16.gwz_ship`;


-- 5. SALES AND PRODUCT LEFT JOIN

SELECT
    s.date_date,
    s.orders_id,
    s.products_id,
    s.turnover,
    s.qty,
    p.purchase_price,

    -- Calculate purchase cost
    s.qty * p.purchase_price AS purchase_cost,

    -- Calculate product margin
    s.turnover - (s.qty * p.purchase_price) AS margin

FROM `confident-coder-476807-t1.course16.gwz_sales` AS s

LEFT JOIN `confident-coder-476807-t1.course16.gwz_product` AS p
    ON s.products_id = p.products_id

LIMIT 10;

-- 6. PRIMARY KEY TEST

SELECT
    orders_id,
    products_id,
    COUNT(*) AS row_count

FROM `confident-coder-476807-t1.course16.gwz_sales`

GROUP BY
    orders_id,
    products_id

HAVING COUNT(*) > 1
    OR orders_id IS NULL
    OR products_id IS NULL;
  
  -- 7. CREATE SALES MARGIN TABLE

CREATE TABLE IF NOT EXISTS
`confident-coder-476807-t1.course16.gwz_sales_margin`
AS

SELECT
    s.date_date,
    s.orders_id,
    s.products_id,
    s.turnover,
    s.qty,
    p.purchase_price,

    s.qty * p.purchase_price AS purchase_cost,

    s.turnover - (s.qty * p.purchase_price) AS margin

FROM `confident-coder-476807-t1.course16.gwz_sales` AS s

LEFT JOIN `confident-coder-476807-t1.course16.gwz_product` AS p
    ON s.products_id = p.products_id;


-- 8. SALES MARGIN PRIMARY KEY TEST
-- gwz_sales_margin_pk

SELECT
    orders_id,
    products_id,
    COUNT(*) AS row_count

FROM `confident-coder-476807-t1.course16.gwz_sales_margin`

GROUP BY orders_id, products_id

HAVING COUNT(*) > 1
    OR orders_id IS NULL
    OR products_id IS NULL;

    -- 9. PURCHASE PRICE NULL TEST
-- gwz_sales_margin_pp_not_null

SELECT *
FROM `confident-coder-476807-t1.course16.gwz_sales_margin`

WHERE purchase_price IS NULL;

-- 10. JOIN COMPARISON

SELECT
    'LEFT JOIN' AS join_type,
    COUNT(*) AS row_count
FROM `confident-coder-476807-t1.course16.gwz_sales` AS s
LEFT JOIN `confident-coder-476807-t1.course16.gwz_product` AS p
    ON s.products_id = p.products_id

UNION ALL

SELECT
    'RIGHT JOIN' AS join_type,
    COUNT(*) AS row_count
FROM `confident-coder-476807-t1.course16.gwz_sales` AS s
RIGHT JOIN `confident-coder-476807-t1.course16.gwz_product` AS p
    ON s.products_id = p.products_id

UNION ALL

SELECT
    'INNER JOIN' AS join_type,
    COUNT(*) AS row_count
FROM `confident-coder-476807-t1.course16.gwz_sales` AS s
INNER JOIN `confident-coder-476807-t1.course16.gwz_product` AS p
    ON s.products_id = p.products_id;

    -- 11. PRODUCTS WITHOUT SALES

SELECT
    p.products_id,
    p.purchase_price

FROM `confident-coder-476807-t1.course16.gwz_product` AS p

LEFT JOIN `confident-coder-476807-t1.course16.gwz_sales` AS s
    ON p.products_id = s.products_id

WHERE s.products_id IS NULL;

-- 12. ORDER LEVEL AGGREGATION

CREATE TABLE IF NOT EXISTS
`confident-coder-476807-t1.course16.gwz_orders`
AS

SELECT
    date_date,
    orders_id,
    SUM(qty) AS qty,
    SUM(turnover) AS turnover,
    SUM(purchase_cost) AS purchase_cost,
    SUM(margin) AS margin

FROM `confident-coder-476807-t1.course16.gwz_sales_margin`

GROUP BY date_date, orders_id;

-- 13. ORDERS PRIMARY KEY TEST
-- gwz_orders_pk

SELECT
    orders_id,
    COUNT(*) AS row_count

FROM `confident-coder-476807-t1.course16.gwz_orders`

GROUP BY orders_id

HAVING COUNT(*) > 1
    OR orders_id IS NULL;

-- 14. ORDERS AND SHIPPING LEFT JOIN

CREATE TABLE IF NOT EXISTS
`confident-coder-476807-t1.course16.gwz_orders_operational`
AS

SELECT
    o.date_date,
    o.orders_id,
    o.qty,
    o.turnover,
    o.purchase_cost,
    o.margin,
    s.shipping_fee,
    s.ship_cost,
    s.log_cost,

    -- Calculate operational margin
    o.margin + s.shipping_fee
    - (s.ship_cost + s.log_cost)
    AS operational_margin

FROM `confident-coder-476807-t1.course16.gwz_orders` AS o

LEFT JOIN `confident-coder-476807-t1.course16.gwz_ship` AS s
    ON o.orders_id = s.orders_id;

    -- 15. OPERATIONAL ORDERS PRIMARY KEY TEST

SELECT
    orders_id,
    COUNT(*) AS row_count

FROM `confident-coder-476807-t1.course16.gwz_orders_operational`

GROUP BY orders_id

HAVING COUNT(*) > 1
    OR orders_id IS NULL;

-- 15. OPERATIONAL ORDERS PRIMARY KEY TEST

SELECT
    orders_id,
    COUNT(*) AS row_count

FROM `confident-coder-476807-t1.course16.gwz_orders_operational`

GROUP BY orders_id

HAVING COUNT(*) > 1
    OR orders_id IS NULL;

  -- 17. DAILY FINANCIAL KPI ANALYSIS

CREATE TABLE IF NOT EXISTS
`confident-coder-476807-t1.course16.gwz_finance_day`
AS

SELECT
    date_date,

    COUNT(DISTINCT orders_id) AS total_orders,

    SUM(qty) AS total_quantity,

    ROUND(SUM(turnover), 2) AS turnover,

    ROUND(SUM(purchase_cost), 2) AS purchase_cost,

    ROUND(SUM(margin), 2) AS margin,

    ROUND(SUM(shipping_fee), 2) AS shipping_fee,

    ROUND(SUM(ship_cost), 2) AS ship_cost,

    ROUND(SUM(log_cost), 2) AS log_cost,

    ROUND(SUM(operational_margin), 2)
        AS operational_margin,

    ROUND(
        SAFE_DIVIDE(
            SUM(turnover),
            COUNT(DISTINCT orders_id)
        ), 2
    ) AS average_basket

FROM `confident-coder-476807-t1.course16.gwz_orders_operational`
GROUP BY date_date
ORDER BY date_date DESC;

-- 18. DAILY FINANCIAL PERFORMANCE

-- 18. DAILY FINANCIAL PERFORMANCE

SELECT *
FROM `confident-coder-476807-t1.course16.gwz_finance_day`

ORDER BY date_date DESC

LIMIT 10;


-- 19. PROFITABILITY RATIOS

SELECT
    date_date,
    total_orders,
    turnover,
    margin,
    operational_margin,
    average_basket,

    ROUND(
        SAFE_DIVIDE(margin, turnover) * 100, 2
    ) AS gross_margin_rate,

    ROUND(
        SAFE_DIVIDE(operational_margin, turnover) * 100, 2
    ) AS operational_margin_rate

FROM `confident-coder-476807-t1.course16.gwz_finance_day`

ORDER BY date_date DESC

LIMIT 10;