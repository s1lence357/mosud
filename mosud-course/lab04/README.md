# Практическая работа № 4. Соединения отношений и сложные JOIN

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4  
**СУБД:** PostgreSQL 17

## Что делает работа

Отзывы и опоздания доставки с географией клиента.

## Порядок выполнения

Подключиться к базе olist после выполнения практики 1. Выполнить `lab04.sql`.

## Реализация

orders → customers (N:1), orders → reviews (1:N). Основной запрос: π(σ(delivered_date IS NOT NULL)(orders ⋈ customers ⋈ reviews)). LEFT JOIN сохраняет заказы без отзывов; NOT EXISTS находит их. Предварительная агрегация позиций и отзывов устраняет размножение.

## Результаты и проверки
Отзывы и опоздания	orders → order_reviews; добавить клиента и длительность опоздания.
| Соединение | SUM(price) | COUNT(*) |
|---|---:|---:|
| Исходное | 13 527 224,77 | 112 372 |
| После агрегации | 13 466 945,00 | 97 917 |

Завышение суммы: 60 279,77. Предварительная агрегация устраняет размножение стоимости. Получен список заказов без отзывов.

## Контрольные вопросы

Соединение двух дочерних таблиц создаёт произведение их кратностей. LEFT JOIN с проверкой отсутствующего ключа эквивалентен NOT EXISTS при корректном ключе. Эквисоединение — выборка равных ключей из декартова произведения.

## SQL

### lab04.sql

```sql
-- Вариант 4. Практическая № 4
-- Студент: Пиминов М.С.
-- Группа: ИНБО-21-23
-- orders N:1 customers; orders 1:N reviews. Зерно: заказ и отзыв.
-- π(σ(orders ⋈ customers ⋈ reviews))
SELECT o.order_id,c.customer_state,r.review_id,r.review_score,o.order_delivered_customer_date-o.order_estimated_delivery_date AS delay FROM olist.orders o JOIN olist.customers c USING(customer_id) JOIN olist.order_reviews r USING(order_id) WHERE o.order_delivered_customer_date IS NOT NULL;
SELECT o.order_id,r.review_score FROM olist.orders o LEFT JOIN olist.order_reviews r USING(order_id);
SELECT o.order_id FROM olist.orders o WHERE NOT EXISTS(SELECT 1 FROM olist.order_reviews r WHERE r.order_id=o.order_id);
-- Ошибка: позиции N:1 заказ 1:N отзывы, сумма повторяется.
SELECT sum(i.price),count(*) FROM olist.order_items i JOIN olist.order_reviews r USING(order_id);
-- Исправление: один агрегат на заказ с каждой стороны.
WITH i AS (SELECT order_id,sum(price) AS revenue FROM olist.order_items GROUP BY order_id),r AS (SELECT order_id,avg(review_score) AS score FROM olist.order_reviews GROUP BY order_id) SELECT sum(i.revenue),count(*) FROM i JOIN r USING(order_id);
```

## Скриншоты выполнения

![Результат 1](screenshots/result-01.webp)

![Результат 2](screenshots/result-02.webp)

![Результат 3](screenshots/result-03.webp)

![Результат 4](screenshots/result-04.webp)

![Результат 5](screenshots/result-05.webp)

