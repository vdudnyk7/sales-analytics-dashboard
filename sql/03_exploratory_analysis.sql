
USE superstore_db;

-- 1 KPI за весь період 2014-2017
SELECT
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value,
    ROUND(AVG(shipping_days), 2) AS avg_shipping_days
FROM orders_clean;

-- 2 Динаміка по роках і темп зростання (YoY Growth)
WITH yearly_sales AS (
    SELECT
        YEAR(order_date) AS order_year,
        COUNT(DISTINCT order_id) AS total_orders,
        ROUND(SUM(sales), 2) AS total_sales,
        ROUND(SUM(profit), 2) AS total_profit,
        ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
    FROM orders_clean
    GROUP BY YEAR(order_date)
)
SELECT
    order_year,
    total_orders,
    total_sales,
    total_profit,
    profit_margin_pct,
    ROUND(
        (total_sales - LAG(total_sales) OVER (ORDER BY order_year))
        / LAG(total_sales) OVER (ORDER BY order_year) * 100,
        2
    ) AS yoy_sales_growth_pct
FROM yearly_sales
ORDER BY order_year;


-- 3 Сезонність продажів по місяцях (сумарно за 4 роки)
SELECT
    MONTH(order_date) AS month_num,
    MONTHNAME(order_date) AS month_name,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM orders_clean
GROUP BY MONTH(order_date), MONTHNAME(order_date)
ORDER BY month_num;

-- 4 Прибутковість за категоріями і підкатегоріями

WITH subcat_metrics AS (
    SELECT
        category,
        sub_category,
        ROUND(SUM(sales), 2) AS total_sales,
        ROUND(SUM(profit), 2) AS total_profit,
        ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct,
        ROUND(AVG(discount) * 100, 2) AS avg_discount_pct
    FROM orders_clean
    GROUP BY category, sub_category
)
SELECT
    category,
    sub_category,
    total_sales,
    total_profit,
    profit_margin_pct,
    avg_discount_pct,
    ROUND(total_sales / SUM(total_sales) OVER () * 100, 2) AS sales_share_pct
FROM subcat_metrics
ORDER BY total_profit ASC;


-- 5 Регіональна ефективність
SELECT
    region,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(discount) * 100, 2) AS avg_discount_pct
FROM orders_clean
GROUP BY region
ORDER BY total_profit DESC;

-- 6 Сегменти клієнтів
SELECT
    segment,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM orders_clean
GROUP BY segment
ORDER BY total_sales DESC;

-- 7 вплив розміру знижки на прибутковість
WITH discount_groups AS (
    SELECT
        sales,
        profit,
        CASE
            WHEN discount = 0 THEN 1
            WHEN discount <= 0.20 THEN 2
            WHEN discount <= 0.40 THEN 3
            ELSE 4
        END AS bucket_order,
        CASE
            WHEN discount = 0 THEN '0% (No Discount)'
            WHEN discount <= 0.20 THEN '1% - 20%'
            WHEN discount <= 0.40 THEN '21% - 40%'
            ELSE 'Over 40%'
        END AS discount_bucket
    FROM orders_clean
)
SELECT
    discount_bucket,
    COUNT(*) AS line_items,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM discount_groups
GROUP BY bucket_order, discount_bucket
ORDER BY bucket_order;

-- 8 Збиткові штати

SELECT
    region,
    state,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(discount) * 100, 2) AS avg_discount_pct
FROM orders_clean
GROUP BY region, state
HAVING SUM(profit) < 0
ORDER BY total_profit ASC;

-- 9 топ 10 найзбитковіших товарів
SELECT
    category,
    sub_category,
    product_name,
    COUNT(*) AS times_ordered,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(discount) * 100, 2) AS avg_discount_pct
FROM orders_clean
GROUP BY category, sub_category, product_name
ORDER BY total_profit ASC
LIMIT 10;