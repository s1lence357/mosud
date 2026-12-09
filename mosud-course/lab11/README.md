# Практическая работа № 11. Представления, CTE и рекурсия

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4  
**СУБД:** PostgreSQL 17

## Что делает работа

Построить сводки заказов и географическое дерево BR → PR → города.

## Порядок выполнения

Подключиться к базе olist после выполнения практики 1. Выполнить `lab11.sql`.

## Реализация

v_order_summary агрегирует позиции до заказа; mv_monthly_state_sales хранит месячные итоги. Три CTE рассчитывают рейтинг штатов. geo_tree содержит до 20 популярных городов на штат. Рекурсия идёт от PR вниз и от города вверх; массив path защищает от повторного посещения.

## Результаты и проверки

Рейтинг охватывает 27 штатов.

| Штат | Сумма price + freight_value | Ранг |
|---|---:|---:|
| SP | 5 921 678,12 | 1 |
| RJ | 2 129 681,98 | 2 |
| MG | 1 856 161,49 | 3 |
| RS | 885 826,76 | 4 |
| PR | 800 935,44 | 5 |

Рекурсивный обход PR: корень и 20 городов (21 узел). Обратный путь: apucarana → PR → Brazil, глубина 0–2. Подсчёт потомков выполнен для всех 27 штатов; PR — 20. Модель ограничена 20 наиболее частыми городами каждого штата, а не всеми городами.

## Контрольные вопросы

VIEW хранит запрос, MATERIALIZED VIEW — результат. Рекурсия завершается, когда очередная итерация не добавляет строк. Достижимость по цепочке связей соответствует транзитивному замыканию.

## SQL

### lab11.sql

```sql
-- Вариант 4. Практическая № 11
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
CREATE OR REPLACE VIEW lab.v_order_summary AS SELECT o.order_id,o.order_purchase_timestamp,c.customer_state,count(i.order_item_id) AS items,coalesce(sum(i.price+i.freight_value),0) AS total FROM olist.orders o JOIN olist.customers c USING(customer_id) LEFT JOIN olist.order_items i USING(order_id) GROUP BY o.order_id,o.order_purchase_timestamp,c.customer_state;
CREATE MATERIALIZED VIEW lab.mv_monthly_state_sales AS SELECT date_trunc('month',order_purchase_timestamp) AS month,customer_state,count(*) AS orders,sum(total) AS total FROM lab.v_order_summary GROUP BY 1,2;
REFRESH MATERIALIZED VIEW lab.mv_monthly_state_sales;
WITH monthly AS (SELECT * FROM lab.mv_monthly_state_sales), totals AS (SELECT customer_state,sum(total) AS total FROM monthly GROUP BY 1), ranked AS (SELECT *,dense_rank() OVER(ORDER BY total DESC) AS rank FROM totals) SELECT * FROM ranked;
CREATE TABLE lab.geo_tree(node_id text PRIMARY KEY,parent_id text REFERENCES lab.geo_tree,node_type text NOT NULL CHECK(node_type IN ('country','state','city')),node_name text NOT NULL);
INSERT INTO lab.geo_tree VALUES('BR',NULL,'country','Brazil');
INSERT INTO lab.geo_tree SELECT DISTINCT 'ST:'||customer_state,'BR','state',customer_state FROM olist.customers WHERE customer_state IS NOT NULL;
INSERT INTO lab.geo_tree SELECT 'CT:'||customer_state||':'||customer_city,'ST:'||customer_state,'city',customer_city FROM (SELECT customer_state,customer_city,row_number() OVER(PARTITION BY customer_state ORDER BY count(*) DESC,customer_city) AS rn FROM olist.customers WHERE customer_state IS NOT NULL AND customer_city IS NOT NULL GROUP BY 1,2) s WHERE rn<=20;
WITH RECURSIVE tree AS (SELECT *,0 AS depth,ARRAY[node_id] AS path FROM lab.geo_tree WHERE node_id='ST:PR' UNION ALL SELECT g.*,t.depth+1,t.path||g.node_id FROM tree t JOIN lab.geo_tree g ON g.parent_id=t.node_id WHERE NOT g.node_id=ANY(t.path)) SELECT depth,node_id,path,node_name FROM tree ORDER BY path;
WITH RECURSIVE ancestors AS (SELECT *,0 AS depth,ARRAY[node_id] AS path FROM lab.geo_tree WHERE node_id=(SELECT min(node_id) FROM lab.geo_tree WHERE parent_id='ST:PR') UNION ALL SELECT g.*,a.depth+1,a.path||g.node_id FROM ancestors a JOIN lab.geo_tree g ON g.node_id=a.parent_id WHERE NOT g.node_id=ANY(a.path)) SELECT depth,node_id,path,node_name FROM ancestors;
WITH RECURSIVE descendants AS (SELECT node_id AS root,node_id FROM lab.geo_tree WHERE node_type='state' UNION ALL SELECT d.root,g.node_id FROM descendants d JOIN lab.geo_tree g ON g.parent_id=d.node_id) SELECT root,count(*)-1 AS descendants FROM descendants GROUP BY root;
```

## Скриншоты выполнения

![Результат 1](screenshots/result-01.webp)

![Результат 2](screenshots/result-02.webp)

![Результат 3](screenshots/result-03.webp)

![Результат 4](screenshots/result-04.webp)

