# Практическая работа № 7. NULL и качество данных

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4 (работа общая)  
**СУБД:** PostgreSQL 17

## Что делает работа

Проверить пропуски в orders, products, order_reviews.

## Порядок выполнения

Подключиться к базе olist после выполнения практики 1. Выполнить `lab07.sql`.

## Реализация

Профилирование через jsonb_each охватывает все столбцы. Сравниваются COUNT, IS NULL, IS DISTINCT FROM, NOT IN и NOT EXISTS, фильтры ON/WHERE. COALESCE заменяет отсутствующий текст, NULLIF защищает деление.

## Результаты и проверки

| Таблица | Поля с NULL | Количество |
|---|---|---:|
| orders | order_approved_at | 160 |
| orders | order_delivered_carrier_date | 1783 |
| orders | order_delivered_customer_date | 2965 |
| products | category, description length, name length, photos (каждое) | 610 |
| products | height, length, weight, width (каждое) | 2 |
| order_reviews | review_comment_message | 58247 |
| order_reviews | review_comment_title | 87656 |

Остальные поля в профилях: 0 NULL. COUNT(*) = 99441, COUNT(дата доставки) = 96476. Сравнения = NULL и <> NULL: 0 строк. IS NULL: 2965; IS NOT NULL: 96476. IS DISTINCT FROM: true/false. NOT IN с NULL: 0; NOT EXISTS: 99440. LEFT JOIN с фильтром в ON: 99441 заказ; фильтр в WHERE: 76120. Последующие проверки COALESCE, NULLIF и качества отдельно не подтверждены.

## Контрольные вопросы

NULL = NULL даёт UNKNOWN. WHERE оставляет только TRUE, поэтому может убрать строки LEFT JOIN. NOT EXISTS не отравляется посторонним NULL. Отсутствие текста отзыва естественно, отсутствие даты у delivered — проблема.

## SQL

### lab07.sql

```sql
-- Вариант 4. Практическая № 7
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
-- Профиль NULL всех столбцов, включая обязательные.
SELECT 'orders' AS table_name, j.key AS column_name,count(*) FILTER(WHERE j.value='null'::jsonb) AS nulls FROM olist.orders a CROSS JOIN LATERAL jsonb_each(to_jsonb(a)) j GROUP BY j.key ORDER BY j.key;
SELECT 'products' AS table_name, j.key AS column_name,count(*) FILTER(WHERE j.value='null'::jsonb) AS nulls FROM olist.products a CROSS JOIN LATERAL jsonb_each(to_jsonb(a)) j GROUP BY j.key ORDER BY j.key;
SELECT 'order_reviews' AS table_name, j.key AS column_name,count(*) FILTER(WHERE j.value='null'::jsonb) AS nulls FROM olist.order_reviews a CROSS JOIN LATERAL jsonb_each(to_jsonb(a)) j GROUP BY j.key ORDER BY j.key;
SELECT count(*),count(order_delivered_customer_date) FROM olist.orders;
SELECT count(*) FROM olist.orders WHERE order_delivered_customer_date=NULL;
SELECT count(*) FROM olist.orders WHERE order_delivered_customer_date<>NULL;
SELECT count(*) FROM olist.orders WHERE order_delivered_customer_date IS NULL;
SELECT count(*) FROM olist.orders WHERE order_delivered_customer_date IS NOT NULL;
SELECT NULL::int IS DISTINCT FROM 1, NULL::int IS DISTINCT FROM NULL::int;
CREATE TEMP TABLE temp_ids(id text);
INSERT INTO temp_ids SELECT order_id FROM olist.orders LIMIT 1;
INSERT INTO temp_ids VALUES(NULL);
SELECT count(*) FROM olist.orders WHERE order_id NOT IN (SELECT id FROM temp_ids);
SELECT count(*) FROM olist.orders o WHERE NOT EXISTS(SELECT 1 FROM temp_ids t WHERE t.id=o.order_id);
SELECT count(DISTINCT o.order_id) FROM olist.orders o LEFT JOIN olist.order_reviews r ON r.order_id=o.order_id AND r.review_score>=4;
SELECT count(DISTINCT o.order_id) FROM olist.orders o LEFT JOIN olist.order_reviews r ON r.order_id=o.order_id WHERE r.review_score>=4;
SELECT coalesce(review_comment_message,'Нет комментария') FROM olist.order_reviews LIMIT 20;
SELECT 1.0/nullif(0,0);
SELECT 'delivery' AS metric,100.0*count(*) FILTER(WHERE order_delivered_customer_date IS NULL)/nullif(count(*),0) AS pct FROM olist.orders UNION ALL SELECT 'category',100.0*count(*) FILTER(WHERE product_category_name IS NULL)/nullif(count(*),0) FROM olist.products UNION ALL SELECT 'review',100.0*count(*) FILTER(WHERE review_comment_message IS NULL)/nullif(count(*),0) FROM olist.order_reviews;
-- Отсутствие комментария естественно; отсутствие даты у delivered — проблема качества.
SELECT order_id FROM olist.orders WHERE order_status='delivered' AND order_delivered_customer_date IS NULL;
DROP TABLE temp_ids;
```

## Скриншоты выполнения

![Результат 1](screenshots/result-01.png)

![Результат 2](screenshots/result-02.png)

![Результат 3](screenshots/result-03.webp)

![Результат 4](screenshots/result-04.webp)

![Результат 5](screenshots/result-05.webp)

![Результат 6](screenshots/result-06.webp)

![Результат 7](screenshots/result-07.webp)

![Результат 8](screenshots/result-08.webp)

![Результат 9](screenshots/result-09.webp)

![Результат 10](screenshots/result-10.webp)

![Результат 11](screenshots/result-11.webp)

![Результат 12](screenshots/result-12.webp)

![Результат 13](screenshots/result-13.png)

