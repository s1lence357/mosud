-- Вариант 4. Практическая № 4
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
-- orders N:1 customers; orders 1:N reviews. Зерно: заказ и отзыв.
-- π(σ(orders ⋈ customers ⋈ reviews))
SELECT o.order_id,c.customer_state,r.review_id,r.review_score,o.order_delivered_customer_date-o.order_estimated_delivery_date AS delay FROM olist.orders o JOIN olist.customers c USING(customer_id) JOIN olist.order_reviews r USING(order_id) WHERE o.order_delivered_customer_date IS NOT NULL;
SELECT o.order_id,r.review_score FROM olist.orders o LEFT JOIN olist.order_reviews r USING(order_id);
SELECT o.order_id FROM olist.orders o WHERE NOT EXISTS(SELECT 1 FROM olist.order_reviews r WHERE r.order_id=o.order_id);
-- Ошибка: позиции N:1 заказ 1:N отзывы, сумма повторяется.
SELECT sum(i.price),count(*) FROM olist.order_items i JOIN olist.order_reviews r USING(order_id);
-- Исправление: один агрегат на заказ с каждой стороны.
WITH i AS (SELECT order_id,sum(price) AS revenue FROM olist.order_items GROUP BY order_id),r AS (SELECT order_id,avg(review_score) AS score FROM olist.order_reviews GROUP BY order_id) SELECT sum(i.revenue),count(*) FROM i JOIN r USING(order_id);
