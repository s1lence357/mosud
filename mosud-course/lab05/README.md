# Практическая работа № 5. Кванторы и реляционное деление

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4  
**СУБД:** PostgreSQL 17

## Что делает работа

Категории доставленных заказов во всех штатах GO, DF, MT.

## Порядок выполнения

Подключиться к базе olist после выполнения практики 1. Выполнить `lab05.sql`.

## Реализация

states5 задаёт делитель; sales5 — продажи. x5 использует двойной NOT EXISTS, y5 — GROUP BY/HAVING, z5 — EXCEPT. Диагностика показывает число заказов по штатам; дополнительный запрос находит продавцов.

## Результаты и проверки

Три решения возвращают одинаковые категории; двусторонняя проверка EXCEPT пуста. Для alimentos число различных заказов: DF — 7, GO — 6, MT — 6. Пустой делитель и выбор продавцов также отработали. Полное число категорий на скриншотах не видно.

## Контрольные вопросы

Для всех x P(x) означает отсутствие x, для которого P(x) ложно. COUNT DISTINCT сравнивается с числом обязательных штатов. Пустое универсальное условие истинно.

## SQL

### lab05.sql

```sql
-- Вариант 4. Практическая № 5
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
CREATE TEMP VIEW states5 AS SELECT * FROM (VALUES ('GO'),('DF'),('MT')) s(state);
CREATE TEMP VIEW sales5 AS SELECT p.product_category_name AS category,c.customer_state AS state,o.order_id,i.seller_id FROM olist.orders o JOIN olist.customers c USING(customer_id) JOIN olist.order_items i USING(order_id) JOIN olist.products p USING(product_id) WHERE o.order_status='delivered' AND p.product_category_name IS NOT NULL;
CREATE TEMP VIEW cats5 AS SELECT DISTINCT category FROM sales5;
CREATE TEMP VIEW x5 AS SELECT category FROM cats5 c WHERE NOT EXISTS(SELECT 1 FROM states5 t WHERE NOT EXISTS(SELECT 1 FROM sales5 s WHERE s.category=c.category AND s.state=t.state));
CREATE TEMP VIEW y5 AS SELECT c.category FROM cats5 c LEFT JOIN sales5 s ON s.category=c.category AND s.state IN (SELECT state FROM states5) GROUP BY c.category HAVING count(DISTINCT s.state)=(SELECT count(*) FROM states5);
CREATE TEMP VIEW z5 AS SELECT category FROM cats5 c WHERE NOT EXISTS(SELECT state FROM states5 EXCEPT SELECT state FROM sales5 s WHERE s.category=c.category);
SELECT * FROM x5; SELECT * FROM y5; SELECT * FROM z5;
(SELECT * FROM x5 EXCEPT SELECT * FROM y5) UNION ALL (SELECT * FROM y5 EXCEPT SELECT * FROM x5) UNION ALL (SELECT * FROM x5 EXCEPT SELECT * FROM z5) UNION ALL (SELECT * FROM z5 EXCEPT SELECT * FROM x5);
SELECT category,state,count(DISTINCT order_id) FROM sales5 WHERE category=(SELECT min(category) FROM x5) AND state IN (SELECT state FROM states5) GROUP BY 1,2;
-- Пустой делитель: универсальное условие истинно для всех категорий.
WITH empty_states AS (SELECT state FROM states5 WHERE false) SELECT category FROM cats5 c WHERE NOT EXISTS(SELECT state FROM empty_states EXCEPT SELECT state FROM sales5 s WHERE s.category=c.category);
SELECT seller_id FROM sales5 WHERE state IN (SELECT state FROM states5) GROUP BY seller_id HAVING count(DISTINCT state)=3;
DROP VIEW x5,y5,z5,cats5,sales5,states5;
```

## Скриншоты выполнения

![Результат 1](screenshots/result-01.webp)

![Результат 2](screenshots/result-02.webp)

![Результат 3](screenshots/result-03.webp)

![Результат 4](screenshots/result-04.webp)

![Результат 5](screenshots/result-05.webp)

![Результат 6](screenshots/result-06.webp)

![Результат 7](screenshots/result-07.webp)

