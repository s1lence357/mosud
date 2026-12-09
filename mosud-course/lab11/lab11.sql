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
