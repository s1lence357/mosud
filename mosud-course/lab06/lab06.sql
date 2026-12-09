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
