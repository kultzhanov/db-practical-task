BEGIN;

CREATE SCHEMA analytics;

CREATE TABLE analytics.dim_date (day date PRIMARY KEY);
CREATE TABLE analytics.dim_customer (
    customer_id integer PRIMARY KEY, full_name text NOT NULL
);
CREATE TABLE analytics.dim_product (
    product_id integer PRIMARY KEY, sku text NOT NULL UNIQUE,
    product_name text NOT NULL, category_name text NOT NULL
);
CREATE TABLE analytics.fact_sales (
    order_id integer NOT NULL,
    line_no integer NOT NULL,
    order_day date NOT NULL REFERENCES analytics.dim_date,
    customer_id integer NOT NULL REFERENCES analytics.dim_customer,
    product_id integer NOT NULL REFERENCES analytics.dim_product,
    quantity integer NOT NULL CHECK (quantity > 0),
    sales_amount numeric(22,2) NOT NULL CHECK (sales_amount > 0),
    PRIMARY KEY (order_id, line_no)
);

INSERT INTO analytics.dim_date SELECT DISTINCT placed_at::date FROM orders;
INSERT INTO analytics.dim_customer SELECT customer_id, full_name FROM customers;
INSERT INTO analytics.dim_product
SELECT product_id, sku, p.name, c.name
FROM products AS p JOIN categories AS c USING (category_id);

INSERT INTO analytics.fact_sales
SELECT order_id, line_no, placed_at::date, customer_id, product_id,
    quantity, quantity * unit_price
FROM order_items JOIN orders USING (order_id)
WHERE status_code = 'paid';

COMMIT;

SELECT d.day, p.category_name, SUM(f.quantity) AS units,
    SUM(f.sales_amount) AS sales_amount
FROM analytics.fact_sales AS f
JOIN analytics.dim_date AS d ON d.day = f.order_day
JOIN analytics.dim_product AS p USING (product_id)
WHERE d.day = date '2025-01-01'
GROUP BY d.day, p.category_name
ORDER BY p.category_name;
