-- Вариант 4. Практическая № 1
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
CREATE SCHEMA IF NOT EXISTS olist;
CREATE SCHEMA IF NOT EXISTS lab;
CREATE TABLE IF NOT EXISTS olist.customers (customer_id text PRIMARY KEY, customer_unique_id text, customer_zip_code_prefix integer, customer_city text, customer_state text);
CREATE TABLE IF NOT EXISTS olist.geolocation (geolocation_zip_code_prefix integer, geolocation_lat numeric(12,8), geolocation_lng numeric(12,8), geolocation_city text, geolocation_state text);
CREATE TABLE IF NOT EXISTS olist.orders (order_id text PRIMARY KEY, customer_id text NOT NULL REFERENCES olist.customers, order_status text, order_purchase_timestamp timestamp, order_approved_at timestamp, order_delivered_carrier_date timestamp, order_delivered_customer_date timestamp, order_estimated_delivery_date timestamp);
CREATE TABLE IF NOT EXISTS olist.products (product_id text PRIMARY KEY, product_category_name text, product_name_lenght integer, product_description_lenght integer, product_photos_qty integer, product_weight_g integer, product_length_cm integer, product_height_cm integer, product_width_cm integer);
CREATE TABLE IF NOT EXISTS olist.sellers (seller_id text PRIMARY KEY, seller_zip_code_prefix integer, seller_city text, seller_state text);
CREATE TABLE IF NOT EXISTS olist.order_items (order_id text REFERENCES olist.orders, order_item_id integer, product_id text NOT NULL REFERENCES olist.products, seller_id text NOT NULL REFERENCES olist.sellers, shipping_limit_date timestamp, price numeric(10,2), freight_value numeric(10,2), PRIMARY KEY(order_id,order_item_id));
CREATE TABLE IF NOT EXISTS olist.order_payments (order_id text REFERENCES olist.orders, payment_sequential integer, payment_type text, payment_installments integer, payment_value numeric(10,2), PRIMARY KEY(order_id,payment_sequential));
CREATE TABLE IF NOT EXISTS olist.order_reviews (review_id text, order_id text REFERENCES olist.orders, review_score smallint, review_comment_title text, review_comment_message text, review_creation_date timestamp, review_answer_timestamp timestamp, PRIMARY KEY(review_id,order_id));
CREATE TABLE IF NOT EXISTS olist.product_category_name_translation (product_category_name text PRIMARY KEY, product_category_name_english text);