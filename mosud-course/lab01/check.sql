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