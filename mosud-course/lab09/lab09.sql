-- Вариант 4. Практическая № 9
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
-- ФЗ: coupon_code -> valid_from,valid_to,discount; customer_id -> customer_city.
-- Категория не определяется купоном по заданным ФЗ; ключ плоского отношения
-- (coupon_code,customer_id,use_date,category_name), если купон имеет несколько категорий.
-- Использование идентифицируется (coupon_code,customer_id,use_date).
-- 2НФ: выделяем купоны, клиентов, использования и категории использования.
-- 3НФ/НФБК: в каждом отношении детерминант является ключом; транзитивных ФЗ нет.
-- Соединение без потерь: каждый выделенный справочник соединяется по своему ключу;
-- связь категории с конкретным использованием сохраняется отдельным отношением.
-- INSERT: нельзя добавить купон без использования; UPDATE: скидка дублируется;
-- DELETE: удаление последнего использования теряет сведения о купоне.
CREATE TABLE lab.nf_4_coupon(coupon_code text PRIMARY KEY,valid_from date NOT NULL,valid_to date NOT NULL,discount numeric NOT NULL CHECK(discount BETWEEN 0 AND 100));
CREATE TABLE lab.nf_4_customer(customer_id text PRIMARY KEY,customer_city text);
CREATE TABLE lab.nf_4_use(coupon_code text REFERENCES lab.nf_4_coupon,customer_id text REFERENCES lab.nf_4_customer,use_date date,PRIMARY KEY(coupon_code,customer_id,use_date));
CREATE TABLE lab.nf_4_category_use(coupon_code text,customer_id text,use_date date,category_name text,PRIMARY KEY(coupon_code,customer_id,use_date,category_name),FOREIGN KEY(coupon_code,customer_id,use_date) REFERENCES lab.nf_4_use);
INSERT INTO lab.nf_4_coupon VALUES('A','2018-01-01','2018-12-31',10),('B','2018-01-01','2018-12-31',20),('C','2018-01-01','2018-12-31',30);
INSERT INTO lab.nf_4_customer VALUES('U1','curitiba'),('U2','recife'),('U3','salvador');
INSERT INTO lab.nf_4_use VALUES('A','U1','2018-02-01'),('A','U2','2018-02-02'),('B','U1','2018-02-03'),('C','U3','2018-02-04');
INSERT INTO lab.nf_4_category_use SELECT *, 'books' FROM lab.nf_4_use;
SELECT * FROM lab.nf_4_category_use JOIN lab.nf_4_use USING(coupon_code,customer_id,use_date) JOIN lab.nf_4_coupon USING(coupon_code) JOIN lab.nf_4_customer USING(customer_id);
SELECT * FROM lab.nf_4_coupon;
