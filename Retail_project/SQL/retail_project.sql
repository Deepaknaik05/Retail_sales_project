CREATE DATABASE retail_db;
USE retail_db;
CREATE TABLE categories (
    category_id   INT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);
CREATE TABLE brands (
    brand_id   INT PRIMARY KEY,
    brand_name VARCHAR(100) NOT NULL
);
CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(200) NOT NULL,
    brand_id     INT,
    category_id  INT,
    model_year   INT,
    list_price   DECIMAL(10,2),
    FOREIGN KEY (brand_id)    REFERENCES brands(brand_id),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);
CREATE TABLE stores (
    store_id   INT PRIMARY KEY,
    store_name VARCHAR(100),
    phone      VARCHAR(20),
    email      VARCHAR(100),
    street     VARCHAR(200),
    city       VARCHAR(100),
    state      VARCHAR(50),
    zip_code   VARCHAR(10)
);
CREATE TABLE staffs (
    staff_id   INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name  VARCHAR(50),
    email      VARCHAR(100),
    phone      VARCHAR(20),
    active     INT,
    store_id   INT,
    manager_id INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name  VARCHAR(50),
    last_name   VARCHAR(50),
    phone       VARCHAR(20),
    email       VARCHAR(100),
    street      VARCHAR(200),
    city        VARCHAR(100),
    state       VARCHAR(50),
    zip_code    VARCHAR(10)
);
CREATE TABLE orders (
    order_id      INT PRIMARY KEY,
    customer_id   INT,
    order_status  INT,
    order_date    DATE,
    required_date DATE,
    shipped_date  DATE,
    store_id      INT,
    staff_id      INT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id)    REFERENCES stores(store_id),
    FOREIGN KEY (staff_id)    REFERENCES staffs(staff_id)
);
CREATE TABLE order_items (
    order_id   INT,
    item_id    INT,
    product_id INT,
    quantity   INT,
    list_price DECIMAL(10,2),
    discount   DECIMAL(4,2),
    PRIMARY KEY (order_id, item_id),
    FOREIGN KEY (order_id)  REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE stocks (
    store_id   INT,
    product_id INT,
    quantity   INT,
    PRIMARY KEY (store_id, product_id),
    FOREIGN KEY (store_id)   REFERENCES stores(store_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_items;
-- Top Selling Brands by Region --
SELECT 
    st.state            AS region,
    b.brand_name,
    SUM(oi.quantity)    AS total_units_sold,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_revenue
FROM order_items oi
JOIN orders   o  ON oi.order_id  = o.order_id
JOIN products p  ON oi.product_id = p.product_id
JOIN brands   b  ON p.brand_id   = b.brand_id
JOIN stores   st ON o.store_id   = st.store_id
GROUP BY st.state, b.brand_name
ORDER BY total_revenue DESC;

-- Staff Performance --
SELECT 
    s.staff_id,
    CONCAT(s.first_name, ' ', s.last_name) AS staff_name,
    st.store_name,
    COUNT(o.order_id)  AS orders_handled,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_sales
FROM staffs s
JOIN orders      o  ON s.staff_id  = o.staff_id
JOIN stores      st ON s.store_id  = st.store_id
JOIN order_items oi ON o.order_id  = oi.order_id
GROUP BY s.staff_id, staff_name, st.store_name
ORDER BY total_sales DESC;

-- Order Fulfillment Status

SELECT 
    CASE order_status
        WHEN 1 THEN 'Pending'
        WHEN 2 THEN 'Processing'
        WHEN 3 THEN 'Rejected'
        WHEN 4 THEN 'Completed'
    END             AS status_name,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY order_status;

-- Most Profitable Categories
SELECT 
    c.category_name,
    COUNT(oi.order_id)  AS total_orders,
    SUM(oi.quantity)    AS units_sold,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_revenue
FROM order_items oi
JOIN products   p ON oi.product_id  = p.product_id
JOIN categories c ON p.category_id  = c.category_id
GROUP BY c.category_name
ORDER BY total_revenue DESC;

--  Stock Levels Per Store
SELECT 
    st.store_name,
    p.product_name,
    b.brand_name,
    sk.quantity AS stock_available,
    CASE 
        WHEN sk.quantity = 0  THEN 'Out of Stock'
        WHEN sk.quantity < 10 THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status
FROM stocks sk
JOIN stores   st ON sk.store_id   = st.store_id
JOIN products p  ON sk.product_id = p.product_id
JOIN brands   b  ON p.brand_id    = b.brand_id
ORDER BY sk.quantity ASC;

--  Monthly Order Trends
SELECT 
    YEAR(o.order_date)  AS year,
    MONTH(o.order_date) AS month,
    COUNT(o.order_id)   AS total_orders,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS monthly_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY year, month
ORDER BY year, month;

--  Delayed Shipments
SELECT 
    o.order_id,
    CONCAT(c.first_name,' ',c.last_name) AS customer_name,
    o.order_date,
    o.required_date,
    o.shipped_date,
    DATEDIFF(o.shipped_date, o.required_date) AS days_delayed
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.shipped_date > o.required_date
ORDER BY days_delayed DESC;

-- Customer Demographics
SELECT 
    state,
    city,
    COUNT(customer_id) AS total_customers
FROM customers
GROUP BY state, city
ORDER BY total_customers DESC;

--  Revenue and Discount Analysis
SELECT 
    p.product_name,
    b.brand_name,
    SUM(oi.quantity)                                      AS units_sold,
    AVG(oi.discount) * 100                                AS avg_discount_pct,
    SUM(oi.quantity * oi.list_price)                      AS gross_revenue,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS net_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN brands   b ON p.brand_id    = b.brand_id
GROUP BY p.product_id, p.product_name, b.brand_name
ORDER BY net_revenue DESC;

-- Main Sales Summary View:
CREATE VIEW vw_sales_summary AS
SELECT 
    o.order_id,
    o.order_date,
    o.order_status,
    CONCAT(c.first_name,' ',c.last_name) AS customer_name,
    c.city          AS customer_city,
    c.state         AS customer_state,
    st.store_name,
    st.state        AS store_region,
    CONCAT(s.first_name,' ',s.last_name) AS staff_name,
    p.product_name,
    b.brand_name,
    cat.category_name,
    oi.quantity,
    oi.list_price,
    oi.discount,
    ROUND(oi.quantity * oi.list_price * (1 - oi.discount), 2) AS revenue
FROM orders o
JOIN customers   c   ON o.customer_id  = c.customer_id
JOIN stores      st  ON o.store_id     = st.store_id
JOIN staffs      s   ON o.staff_id     = s.staff_id
JOIN order_items oi  ON o.order_id     = oi.order_id
JOIN products    p   ON oi.product_id  = p.product_id
JOIN brands      b   ON p.brand_id     = b.brand_id
JOIN categories  cat ON p.category_id  = cat.category_id;

-- Stock Status View:
CREATE VIEW vw_stock_status AS
SELECT 
    st.store_name,
    p.product_name,
    b.brand_name,
    cat.category_name,
    sk.quantity,
    CASE 
        WHEN sk.quantity = 0  THEN 'Out of Stock'
        WHEN sk.quantity < 10 THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status
FROM stocks sk
JOIN stores     st  ON sk.store_id   = st.store_id
JOIN products   p   ON sk.product_id = p.product_id
JOIN brands     b   ON p.brand_id    = b.brand_id
JOIN categories cat ON p.category_id = cat.category_id;

SELECT * FROM vw_sales_summary  LIMIT 10;
SELECT * FROM vw_stock_status   LIMIT 10;