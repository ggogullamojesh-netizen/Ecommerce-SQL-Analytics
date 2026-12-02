-- Run in a new empty PostgreSQL database, then import CSVs in table creation order.
-- Customer signup dates use DD-MM-YYYY; set date style before importing.
SET datestyle = 'ISO, DMY';
CREATE TABLE customers (customer_id integer PRIMARY KEY, customer_name text, city text, state text, signup_date date);
CREATE TABLE products (product_id integer PRIMARY KEY, product_name text, category text, list_price numeric(12,2));
CREATE TABLE orders (order_id integer PRIMARY KEY, customer_id integer REFERENCES customers(customer_id), order_date date, order_status text);
CREATE TABLE order_items (order_item_id integer PRIMARY KEY, order_id integer REFERENCES orders(order_id), product_id integer REFERENCES products(product_id), quantity integer, unit_price numeric(12,2), discount_pct numeric(5,2));
CREATE TABLE payments (payment_id integer PRIMARY KEY, order_id integer REFERENCES orders(order_id), payment_method text, payment_status text, amount numeric(12,2));
CREATE TABLE deliveries (delivery_id integer PRIMARY KEY, order_id integer REFERENCES orders(order_id), shipped_date date, promised_date date, delivered_date date, customer_rating numeric(3,1));
