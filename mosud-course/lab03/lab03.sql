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
