CREATE DATABASE IF NOT EXISTS superstore_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE superstore_db;

DROP TABLE IF EXISTS orders;

CREATE TABLE orders (
    row_id INT PRIMARY KEY,
    order_id VARCHAR(25) NOT NULL,
    order_date DATE NOT NULL,
    ship_date DATE NOT NULL,
    ship_mode VARCHAR(30),
    customer_id VARCHAR(20) NOT NULL,
    customer_name VARCHAR(100),
    segment VARCHAR(30),
    country VARCHAR(50),
    city VARCHAR(60),
    state VARCHAR(50),
    postal_code VARCHAR(15),
    region VARCHAR(20),
    product_id VARCHAR(25) NOT NULL,
    category VARCHAR(30),
    sub_category VARCHAR(30),
    product_name VARCHAR(255),
    sales DECIMAL(10, 4) NOT NULL,
    quantity INT NOT NULL,
    discount DECIMAL(4, 2) NOT NULL,
    profit DECIMAL(10, 4) NOT NULL
);


SHOW VARIABLES LIKE 'secure_file_priv';


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/superstore_sales.csv'
INTO TABLE orders
CHARACTER SET latin1
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    row_id, order_id, @order_date, @ship_date, ship_mode,
    customer_id, customer_name, segment, country, city,
    state, postal_code, region, product_id, category,
    sub_category, product_name, sales, quantity, discount, @profit
)
SET
    order_date = STR_TO_DATE(@order_date, '%m/%d/%Y'),
    ship_date  = STR_TO_DATE(@ship_date, '%m/%d/%Y'),
    profit     = CAST(REPLACE(@profit, '\r', '') AS DECIMAL(10, 4));
    
    
SELECT COUNT(*) AS total_rows FROM orders;

SELECT * FROM orders LIMIT 5;





