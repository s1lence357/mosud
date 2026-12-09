# Практическая работа № 2. Множества и мультимножества

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4  
**СУБД:** PostgreSQL 17

## Что делает работа

A — товары доставленных заказов покупателей BA, B — PE.

## Порядок выполнения

Подключиться к базе olist после выполнения практики 1. Выполнить `lab02.sql`.

## Реализация

Временные представления a2 и b2 сохраняют исходные кратности. UNION, INTERSECT и EXCEPT строят множества; UNION ALL сохраняет повторы. Симметрическая разность проверяет коммутативность. EXISTS реализует пересечение.

## Результаты и проверки

| Операция | Строк |
|---|---:|
| A (BA), все | 3683 |
| B (PE), все | 1746 |
| A, уникальные | 2569 |
| B, уникальные | 1318 |
| UNION | 3531 |
| UNION ALL | 5429 |
| INTERSECT | 356 |
| A EXCEPT B | 2213 |
| B EXCEPT A | 962 |

Проверка: 2569 + 1318 − 356 = 3531. UNION ALL сохраняет повторы.

## Контрольные вопросы

UNION требует удаления повторов, поэтому обычно дороже UNION ALL. Без ORDER BY порядок не гарантирован. Мультимножество учитывает кратность элементов.

## SQL

### lab02.sql

```sql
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
```
