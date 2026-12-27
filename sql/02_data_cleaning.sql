USE superstore_db;

-- 1 NULL and ''
SELECT
    COUNT(*) AS total_rows,
    SUM(order_id IS NULL OR order_id = '') AS bad_order_id,
    SUM(order_date IS NULL) AS bad_order_date,
    SUM(ship_date IS NULL) AS bad_ship_date,
    SUM(customer_id IS NULL OR customer_id = '') AS bad_customer_id,
    SUM(postal_code IS NULL OR postal_code = '') AS bad_postal_code,
    SUM(product_id IS NULL OR product_id = '') AS bad_product_id,
    SUM(sales IS NULL) AS bad_sales,
    SUM(quantity IS NULL) AS bad_quantity,
    SUM(discount IS NULL) AS bad_discount,
    SUM(profit IS NULL) AS bad_profit
FROM orders;

-- 2 duplicates
SELECT
    order_id,
    order_date,
    ship_date,
    customer_id,
    product_id,
    sales,
    quantity,
    discount,
    profit,
    COUNT(*) AS duplicate_count
FROM orders
GROUP BY
    order_id, order_date, ship_date, customer_id,
    product_id, sales, quantity, discount, profit
HAVING COUNT(*) > 1;

-- 3 логічні аномалії і діапазони значень
SELECT
    MIN(order_date) AS min_order_date,
    MAX(order_date) AS max_order_date,
    SUM(ship_date < order_date) AS invalid_ship_dates,
    SUM(sales <= 0) AS non_positive_sales,
    SUM(quantity <= 0) AS non_positive_qty,
    SUM(discount < 0 OR discount > 1) AS invalid_discount,
    MIN(profit) AS min_profit,
    MAX(profit) AS max_profit
FROM orders;

-- 4 Одруківки
SELECT DISTINCT segment FROM orders;
SELECT DISTINCT region FROM orders;
SELECT DISTINCT ship_mode FROM orders;
SELECT DISTINCT category, sub_category FROM orders ORDER BY category, sub_category;

-- 5 зайві пробіли в тексті
SELECT
    SUM(CHAR_LENGTH(customer_name) != CHAR_LENGTH(TRIM(customer_name))) AS spaces_customer,
    SUM(CHAR_LENGTH(city) != CHAR_LENGTH(TRIM(city))) AS spaces_city,
    SUM(CHAR_LENGTH(state) != CHAR_LENGTH(TRIM(state))) AS spaces_state,
    SUM(CHAR_LENGTH(product_name) != CHAR_LENGTH(TRIM(product_name))) AS spaces_product
FROM orders;


-- 6 Дивимось на дублікати
USE superstore_db;

SELECT *
FROM orders
WHERE order_id = 'US-2014-150119';

-- 7 Очищене представлення
CREATE OR REPLACE VIEW orders_clean AS
WITH deduplicated AS (
    SELECT
        row_id,
        order_id,
        order_date,
        ship_date,
        DATEDIFF(ship_date, order_date) AS shipping_days,
        ship_mode,
        customer_id,
        customer_name,
        segment,
        country,
        city,
        state,
        postal_code,
        region,
        product_id,
        category,
        sub_category,
        TRIM(product_name) AS product_name,
        sales,
        quantity,
        discount,
        profit,
        ROW_NUMBER() OVER (
            PARTITION BY
                order_id, order_date, ship_date, customer_id,
                product_id, sales, quantity, discount, profit
            ORDER BY row_id
        ) AS rn
    FROM orders
)
SELECT
    row_id,
    order_id,
    order_date,
    ship_date,
    shipping_days,
    ship_mode,
    customer_id,
    customer_name,
    segment,
    country,
    city,
    state,
    postal_code,
    region,
    product_id,
    category,
    sub_category,
    product_name,
    sales,
    quantity,
    discount,
    profit
FROM deduplicated
WHERE rn = 1;

-- 8 Контрольна перевірка
SELECT
    COUNT(*) AS clean_rows,
    SUM(CHAR_LENGTH(product_name) != CHAR_LENGTH(TRIM(product_name))) AS remaining_spaces,
    SUM(order_id = 'US-2014-150119') AS duplicate_order_rows
FROM orders_clean;