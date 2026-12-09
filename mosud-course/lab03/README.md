# Практическая работа № 3. Выборка, проекция и переименование

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4  
**СУБД:** PostgreSQL 17

## Что делает работа

Клиенты SP, RJ, MG с непустым городом; проекция customer_unique_id, city, state.

## Порядок выполнения

Подключиться к базе olist после выполнения практики 1. Выполнить `lab03.sql`.

## Реализация

R = customers; π(unique_id, city, state)(σ(state ∈ {SP,RJ,MG} ∧ city IS NOT NULL)(R)). Переименование выполнено через AS. Две последовательные выборки и ранняя проекция дают эквивалентный результат.

## Результаты и проверки

Фильтрация SP, RJ, MG: 66 233 строки; DISTINCT: 64 010; избыточные повторы: 2 223. Двусторонний EXCEPT ALL вернул 0 строк. Выборки эквивалентны.

## Контрольные вопросы

Выборки коммутативны и допускают разбиение конъюнкции. Математическая проекция устраняет дубликаты. Замкнутость означает, что результат операции снова является отношением.

## SQL

### lab03.sql

```sql
-- Вариант 4. Практическая № 3
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
-- R=customers; π(unique_id,city,state) σ(state∈{SP,RJ,MG} AND city≠NULL)(R).
CREATE TEMP VIEW q3 AS SELECT customer_unique_id,customer_city AS city,customer_state AS state FROM olist.customers WHERE customer_state IN ('SP','RJ','MG') AND customer_city IS NOT NULL;
CREATE TEMP VIEW r3 AS SELECT customer_unique_id,customer_city AS city,customer_state AS state FROM (SELECT * FROM olist.customers WHERE customer_state IN ('SP','RJ','MG')) s WHERE customer_city IS NOT NULL;
SELECT * FROM q3;
SELECT * FROM r3;
(SELECT * FROM q3 EXCEPT ALL SELECT * FROM r3) UNION ALL (SELECT * FROM r3 EXCEPT ALL SELECT * FROM q3);
SELECT * FROM (SELECT customer_unique_id,customer_city AS city,customer_state AS state FROM olist.customers) s WHERE state IN ('SP','RJ','MG') AND city IS NOT NULL;
SELECT count(*) FROM q3;
SELECT count(*) FROM (SELECT DISTINCT * FROM q3) s;
SELECT customer_unique_id,city,state,count(*) FROM q3 GROUP BY 1,2,3 HAVING count(*)>1;
-- Выборки коммутируют. Проекция SQL сохраняет повторы; DISTINCT реализует множество.
DROP VIEW q3,r3;
```
