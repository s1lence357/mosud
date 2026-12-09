-- Вариант 4. Практическая № 2
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
-- A и B: покупки в BA и PE, включая повторения.
CREATE TEMP VIEW a2 AS SELECT i.product_id FROM olist.order_items i JOIN olist.orders o USING(order_id) JOIN olist.customers c USING(customer_id) WHERE o.order_status='delivered' AND c.customer_state='BA';
CREATE TEMP VIEW b2 AS SELECT i.product_id FROM olist.order_items i JOIN olist.orders o USING(order_id) JOIN olist.customers c USING(customer_id) WHERE o.order_status='delivered' AND c.customer_state='PE';
SELECT 'A' AS set_name,count(*),count(DISTINCT product_id) FROM a2 UNION ALL SELECT 'B',count(*),count(DISTINCT product_id) FROM b2;
SELECT * FROM a2 UNION SELECT * FROM b2;
SELECT * FROM a2 UNION ALL SELECT * FROM b2;
SELECT * FROM a2 INTERSECT SELECT * FROM b2;
SELECT * FROM a2 EXCEPT SELECT * FROM b2;
SELECT * FROM b2 EXCEPT SELECT * FROM a2;
-- Коммутативность: ноль строк в обе стороны.
WITH x AS (SELECT * FROM a2 UNION SELECT * FROM b2), y AS (SELECT * FROM b2 UNION SELECT * FROM a2) (SELECT * FROM x EXCEPT SELECT * FROM y) UNION ALL (SELECT * FROM y EXCEPT SELECT * FROM x);
WITH x AS (SELECT * FROM a2 INTERSECT SELECT * FROM b2), y AS (SELECT * FROM b2 INTERSECT SELECT * FROM a2) (SELECT * FROM x EXCEPT SELECT * FROM y) UNION ALL (SELECT * FROM y EXCEPT SELECT * FROM x);
WITH x AS (SELECT * FROM a2 EXCEPT SELECT * FROM b2), y AS (SELECT * FROM b2 EXCEPT SELECT * FROM a2) (SELECT * FROM x EXCEPT SELECT * FROM y) UNION ALL (SELECT * FROM y EXCEPT SELECT * FROM x);
SELECT DISTINCT a.product_id FROM a2 a WHERE EXISTS(SELECT 1 FROM b2 b WHERE b.product_id=a.product_id);
SELECT product_id,count(*) FROM (SELECT * FROM a2 UNION ALL SELECT * FROM b2) s GROUP BY product_id HAVING count(*)>1;
-- UNION, INTERSECT, EXCEPT удаляют дубликаты; ALL сохраняет кратность.
-- Сводка мощностей множеств.
SELECT 'A' AS operation,count(DISTINCT product_id) AS quantity FROM a2
UNION ALL SELECT 'B',count(DISTINCT product_id) FROM b2
UNION ALL SELECT 'A union B',count(*) FROM (SELECT * FROM a2 UNION SELECT * FROM b2) q
UNION ALL SELECT 'A intersect B',count(*) FROM (SELECT * FROM a2 INTERSECT SELECT * FROM b2) q
UNION ALL SELECT 'A minus B',count(*) FROM (SELECT * FROM a2 EXCEPT SELECT * FROM b2) q
UNION ALL SELECT 'B minus A',count(*) FROM (SELECT * FROM b2 EXCEPT SELECT * FROM a2) q;
DROP VIEW a2,b2;
