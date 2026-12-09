-- Вариант 4. Практическая № 7
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
-- Профиль NULL всех столбцов, включая обязательные.
SELECT 'orders' AS table_name, j.key AS column_name,count(*) FILTER(WHERE j.value='null'::jsonb) AS nulls FROM olist.orders a CROSS JOIN LATERAL jsonb_each(to_jsonb(a)) j GROUP BY j.key ORDER BY j.key;
SELECT 'products' AS table_name, j.key AS column_name,count(*) FILTER(WHERE j.value='null'::jsonb) AS nulls FROM olist.products a CROSS JOIN LATERAL jsonb_each(to_jsonb(a)) j GROUP BY j.key ORDER BY j.key;
SELECT 'order_reviews' AS table_name, j.key AS column_name,count(*) FILTER(WHERE j.value='null'::jsonb) AS nulls FROM olist.order_reviews a CROSS JOIN LATERAL jsonb_each(to_jsonb(a)) j GROUP BY j.key ORDER BY j.key;
SELECT count(*),count(order_delivered_customer_date) FROM olist.orders;
SELECT count(*) FROM olist.orders WHERE order_delivered_customer_date=NULL;
SELECT count(*) FROM olist.orders WHERE order_delivered_customer_date<>NULL;
SELECT count(*) FROM olist.orders WHERE order_delivered_customer_date IS NULL;
SELECT count(*) FROM olist.orders WHERE order_delivered_customer_date IS NOT NULL;
SELECT NULL::int IS DISTINCT FROM 1, NULL::int IS DISTINCT FROM NULL::int;
CREATE TEMP TABLE temp_ids(id text);
INSERT INTO temp_ids SELECT order_id FROM olist.orders LIMIT 1;
INSERT INTO temp_ids VALUES(NULL);
SELECT count(*) FROM olist.orders WHERE order_id NOT IN (SELECT id FROM temp_ids);
SELECT count(*) FROM olist.orders o WHERE NOT EXISTS(SELECT 1 FROM temp_ids t WHERE t.id=o.order_id);
SELECT count(DISTINCT o.order_id) FROM olist.orders o LEFT JOIN olist.order_reviews r ON r.order_id=o.order_id AND r.review_score>=4;
SELECT count(DISTINCT o.order_id) FROM olist.orders o LEFT JOIN olist.order_reviews r ON r.order_id=o.order_id WHERE r.review_score>=4;
SELECT coalesce(review_comment_message,'Нет комментария') FROM olist.order_reviews LIMIT 20;
SELECT 1.0/nullif(0,0);
SELECT 'delivery' AS metric,100.0*count(*) FILTER(WHERE order_delivered_customer_date IS NULL)/nullif(count(*),0) AS pct FROM olist.orders UNION ALL SELECT 'category',100.0*count(*) FILTER(WHERE product_category_name IS NULL)/nullif(count(*),0) FROM olist.products UNION ALL SELECT 'review',100.0*count(*) FILTER(WHERE review_comment_message IS NULL)/nullif(count(*),0) FROM olist.order_reviews;
-- Отсутствие комментария естественно; отсутствие даты у delivered — проблема качества.
SELECT order_id FROM olist.orders WHERE order_status='delivered' AND order_delivered_customer_date IS NULL;
DROP TABLE temp_ids;
