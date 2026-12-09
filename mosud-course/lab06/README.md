# Практическая работа № 6. Подзапросы и логика предикатов

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4  
**СУБД:** PostgreSQL 17

## Что делает работа

Покупатели с числом заказов выше среднего по своему штату.

## Порядок выполнения

Подключиться к базе olist после выполнения практики 1. Выполнить `lab06.sql`.

## Реализация

lab06_counts хранит агрегаты по покупателю и штату; lab06_state_stats хранит среднее и минимум. lab06_x использует коррелированный подзапрос, lab06_y — CTE и JOIN. ANY сравнивает с минимумом штата, что эквивалентно сравнению хотя бы с одним количеством заказов.

## Результаты и проверки

| Показатель | Значение |
|---|---:|
| Штаты | 27 |
| Пары покупатель–штат | 96 136 |
| Коррелированный подзапрос | 2962 |
| CTE + JOIN | 2962 |
| Различия EXCEPT | 0 |

Максимум заказов — 17 (SP), минимум — 1. ANY выполнен. Первоначальный вариант был медленным; исправленный материализует количество заказов и статистику по штатам. Время исправленного скрипта не измерено.

## Контрольные вопросы

Коррелированный подзапрос зависит от внешней строки. EXISTS проверяет существование, а не значение. Скалярный подзапрос допускает максимум одну строку.

## SQL

### lab06.sql

```sql
-- Практическая № 6. Пиминов М.С., ИНБО-21-23, вариант 4
CREATE TEMP TABLE IF NOT EXISTS lab06_counts (customer_unique_id text, customer_state text, n bigint);
TRUNCATE lab06_counts;
INSERT INTO lab06_counts SELECT c.customer_unique_id,c.customer_state,COUNT(o.order_id) FROM olist.customers c LEFT JOIN olist.orders o ON o.customer_id=c.customer_id WHERE c.customer_unique_id IS NOT NULL AND c.customer_state IS NOT NULL GROUP BY 1,2;
ANALYZE lab06_counts;
CREATE TEMP TABLE IF NOT EXISTS lab06_state_stats (customer_state text PRIMARY KEY,avg_n numeric,min_n bigint,max_n bigint);
TRUNCATE lab06_state_stats;
INSERT INTO lab06_state_stats SELECT customer_state,AVG(n),MIN(n),MAX(n) FROM lab06_counts GROUP BY 1;
ANALYZE lab06_state_stats;
SELECT * FROM lab06_state_stats ORDER BY customer_state;
CREATE OR REPLACE TEMP VIEW lab06_x AS SELECT c.* FROM lab06_counts c WHERE c.n>(SELECT s.avg_n FROM lab06_state_stats s WHERE s.customer_state=c.customer_state);
SELECT * FROM lab06_x ORDER BY customer_state,n DESC;
CREATE OR REPLACE TEMP VIEW lab06_y AS WITH state_avg AS (SELECT customer_state,AVG(n) AS avg_n FROM lab06_counts GROUP BY 1) SELECT c.* FROM lab06_counts c JOIN state_avg s ON s.customer_state=c.customer_state WHERE c.n>s.avg_n;
SELECT * FROM lab06_y ORDER BY customer_state,n DESC;
(SELECT * FROM lab06_x EXCEPT SELECT * FROM lab06_y) UNION ALL (SELECT * FROM lab06_y EXCEPT SELECT * FROM lab06_x);
SELECT c.* FROM lab06_counts c WHERE c.n>ANY(SELECT s.min_n FROM lab06_state_stats s WHERE s.customer_state=c.customer_state) ORDER BY customer_state,n DESC;
SELECT 'Всего клиентов по штатам' AS metric,COUNT(*) AS result FROM lab06_counts UNION ALL SELECT 'Основное решение',COUNT(*) FROM lab06_x UNION ALL SELECT 'Альтернативное решение',COUNT(*) FROM lab06_y UNION ALL SELECT 'Различия между решениями',COUNT(*) FROM ((SELECT * FROM lab06_x EXCEPT SELECT * FROM lab06_y) UNION ALL (SELECT * FROM lab06_y EXCEPT SELECT * FROM lab06_x)) differences;
```

## Скриншоты выполнения

![Результат 1](screenshots/result-01.webp)

![Результат 2](screenshots/result-02.webp)

![Результат 3](screenshots/result-03.webp)

![Результат 4](screenshots/result-04.webp)

![Результат 5](screenshots/result-05.webp)

![Результат 6](screenshots/result-06.webp)

