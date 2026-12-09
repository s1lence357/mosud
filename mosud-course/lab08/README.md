# Практическая работа № 8. ER-модель: купоны

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4  
**СУБД:** PostgreSQL 17

## Что делает работа

Создать coupons, coupon_uses, coupon_categories и связать их с Olist.

## Порядок выполнения

Подключиться к базе olist после выполнения практики 1. Выполнить `lab08.sql`.

## Реализация

Диаграмма erDiagram.png показывает сущности и связи. Купон имеет много применений и категорий; категория связана через промежуточную таблицу. PK идентифицируют строки, FK связывают заказ, клиента и категорию; UNIQUE запрещает повтор купона в заказе; CHECK ограничивает скидку, лимит и даты; NOT NULL требует обязательные значения.

## Результаты и проверки

Созданы coupons, coupon_uses, coupon_categories. Каталог показывает 24 ограничения: 3 PK, 5 FK, 1 UNIQUE, 3 именованных CHECK и 12 NOT NULL (в каталоге CHECK). Два проверочных запроса вернули пустые результаты; это не доказывает отсутствие данных в таблицах. Отрицательные тесты ограничений не подтверждены.

![ER-диаграмма](erDiagram.png)

## Контрольные вопросы

M:N реализуется таблицей связей. Естественный ключ имеет бизнес-смысл, суррогатный создаётся искусственно. PK, FK, UNIQUE, CHECK и NOT NULL предпочтительны для декларативных правил.

## SQL

### lab08.sql

```sql
-- Вариант 4. Практическая № 8
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
CREATE SCHEMA IF NOT EXISTS lab;
CREATE TABLE lab.coupons(coupon_code text CONSTRAINT pk_coupons PRIMARY KEY, valid_from date NOT NULL,valid_to date NOT NULL,discount numeric NOT NULL CONSTRAINT ck_discount CHECK(discount>0 AND discount<=100),max_uses int NOT NULL CONSTRAINT ck_max_uses CHECK(max_uses>0),CONSTRAINT ck_validity CHECK(valid_to>=valid_from));
CREATE TABLE lab.coupon_uses(use_id bigint GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_coupon_uses PRIMARY KEY,coupon_code text NOT NULL CONSTRAINT fk_use_coupon REFERENCES lab.coupons,customer_id text NOT NULL CONSTRAINT fk_use_customer REFERENCES olist.customers,order_id text NOT NULL CONSTRAINT fk_use_order REFERENCES olist.orders,use_date date NOT NULL,CONSTRAINT uq_coupon_order UNIQUE(coupon_code,order_id));
CREATE TABLE lab.coupon_categories(coupon_code text CONSTRAINT fk_cat_coupon REFERENCES lab.coupons,category_name text CONSTRAINT fk_cat_translation REFERENCES olist.product_category_name_translation,CONSTRAINT pk_coupon_categories PRIMARY KEY(coupon_code,category_name));
INSERT INTO lab.coupons SELECT 'C'||n,'2016-01-01','2018-12-31',n*5,100 FROM generate_series(1,5) n;
INSERT INTO lab.coupon_uses(coupon_code,customer_id,order_id,use_date) SELECT 'C'||row_number() OVER(ORDER BY order_id),customer_id,order_id,order_purchase_timestamp::date FROM (SELECT * FROM olist.orders WHERE order_purchase_timestamp BETWEEN '2016-01-01' AND '2018-12-31' ORDER BY order_id LIMIT 5) s;
INSERT INTO lab.coupon_categories SELECT 'C'||row_number() OVER(ORDER BY product_category_name),product_category_name FROM (SELECT product_category_name FROM olist.product_category_name_translation ORDER BY 1 LIMIT 5) s;
-- INSERT INTO lab.coupons VALUES('BAD','2018-01-01','2017-01-01',10,1); -- ck_validity
-- UPDATE lab.coupons SET discount=101; -- ck_discount
-- INSERT INTO lab.coupon_categories VALUES('missing','missing'); -- FK
-- Лимит применений, соответствие клиента заказу и срок применения требуют межстрочной проверки.
SELECT c.coupon_code,count(u.use_id) AS uses,c.max_uses FROM lab.coupons c LEFT JOIN lab.coupon_uses u USING(coupon_code) GROUP BY c.coupon_code,c.max_uses HAVING count(u.use_id)>c.max_uses;
SELECT u.* FROM lab.coupon_uses u JOIN lab.coupons c USING(coupon_code) JOIN olist.orders o USING(order_id) WHERE u.use_date NOT BETWEEN c.valid_from AND c.valid_to OR u.customer_id<>o.customer_id;
SELECT table_name,constraint_name,constraint_type FROM information_schema.table_constraints WHERE table_schema='lab' AND table_name IN ('coupons','coupon_uses','coupon_categories');
```

## Скриншоты выполнения

![Результат 1](screenshots/result-01.webp)

![Результат 2](screenshots/result-02.webp)

![Результат 3](screenshots/result-03.webp)

