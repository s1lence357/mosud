# Практическая работа № 1. Развёртывание PostgreSQL и загрузка Olist

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4 (работа общая)  
**СУБД:** PostgreSQL 17

## Что делает работа

Подготовить базу olist и отдельную схему lab.

## Порядок выполнения

Поднять контейнер командой из корневого README. Выполнить `schema.sql → import.psql (через psql) → check.sql`.

## Реализация

schema.sql создаёт девять таблиц с первичными и внешними ключами; import.psql загружает CSV в порядке зависимостей; check.sql проверяет количество строк, NULL и ссылочную целостность.

## Результаты и проверки

Все 9 таблиц загружены и проверены по количеству строк.

| Таблица | Строк |
|---|---:|
| customers | 99,441 |
| geolocation | 1,000,163 |
| orders | 99,441 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| products | 32,951 |
| sellers | 3,095 |
| product_category_name_translation | 71 |

Всего: 1 541 922 строки. Проверки ключей отдельно на скриншотах не подтверждены.

## Контрольные вопросы

База содержит схемы, схема группирует объекты. Первичный ключ обеспечивает уникальность и отсутствие NULL; внешний ключ проверяет существование связанной строки.

## SQL

### check.sql

```sql
-- Вариант 4. Практическая № 1
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
SELECT 'customers' AS table_name, count(*) AS rows FROM olist.customers
UNION ALL
SELECT 'geolocation' AS table_name, count(*) AS rows FROM olist.geolocation
UNION ALL
SELECT 'orders' AS table_name, count(*) AS rows FROM olist.orders
UNION ALL
SELECT 'products' AS table_name, count(*) AS rows FROM olist.products
UNION ALL
SELECT 'sellers' AS table_name, count(*) AS rows FROM olist.sellers
UNION ALL
SELECT 'order_items' AS table_name, count(*) AS rows FROM olist.order_items
UNION ALL
SELECT 'order_payments' AS table_name, count(*) AS rows FROM olist.order_payments
UNION ALL
SELECT 'order_reviews' AS table_name, count(*) AS rows FROM olist.order_reviews
UNION ALL
SELECT 'product_category_name_translation' AS table_name, count(*) AS rows FROM olist.product_category_name_translation;
SELECT count(*) AS null_customers FROM olist.customers WHERE customer_id IS NULL;
SELECT count(*) AS null_geolocation FROM olist.geolocation WHERE geolocation_zip_code_prefix IS NULL;
SELECT count(*) AS null_orders FROM olist.orders WHERE order_id IS NULL;
SELECT count(*) AS null_products FROM olist.products WHERE product_id IS NULL;
SELECT count(*) AS null_sellers FROM olist.sellers WHERE seller_id IS NULL;
SELECT count(*) AS null_order_items FROM olist.order_items WHERE order_id IS NULL;
SELECT count(*) AS null_order_payments FROM olist.order_payments WHERE order_id IS NULL;
SELECT count(*) AS null_order_reviews FROM olist.order_reviews WHERE review_id IS NULL;
SELECT count(*) AS null_product_category_name_translation FROM olist.product_category_name_translation WHERE product_category_name IS NULL;
SELECT count(*) AS orphan_orders_customer_id FROM olist.orders a LEFT JOIN olist.customers b ON a.customer_id=b.customer_id WHERE b.customer_id IS NULL;
SELECT count(*) AS orphan_order_items_order_id FROM olist.order_items a LEFT JOIN olist.orders b ON a.order_id=b.order_id WHERE b.order_id IS NULL;
SELECT count(*) AS orphan_order_items_product_id FROM olist.order_items a LEFT JOIN olist.products b ON a.product_id=b.product_id WHERE b.product_id IS NULL;
SELECT count(*) AS orphan_order_items_seller_id FROM olist.order_items a LEFT JOIN olist.sellers b ON a.seller_id=b.seller_id WHERE b.seller_id IS NULL;
SELECT count(*) AS orphan_order_payments_order_id FROM olist.order_payments a LEFT JOIN olist.orders b ON a.order_id=b.order_id WHERE b.order_id IS NULL;
SELECT count(*) AS orphan_order_reviews_order_id FROM olist.order_reviews a LEFT JOIN olist.orders b ON a.order_id=b.order_id WHERE b.order_id IS NULL;
ANALYZE olist.customers;
ANALYZE olist.geolocation;
ANALYZE olist.orders;
ANALYZE olist.products;
ANALYZE olist.sellers;
ANALYZE olist.order_items;
ANALYZE olist.order_payments;
ANALYZE olist.order_reviews;
ANALYZE olist.product_category_name_translation;
```

### schema.sql

```sql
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
```
