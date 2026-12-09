# МОСУД — практические работы PostgreSQL 17

**Студент:** Пиминов М.С.  
**Группа:** ИНБО-21-23  
**Вариант:** 4

## Содержание

| Каталог | Тема |
|---|---|
| [lab01](lab01/README.md) | Развёртывание PostgreSQL и загрузка Olist |
| [lab02](lab02/README.md) | Множества и мультимножества |
| [lab03](lab03/README.md) | Выборка, проекция и переименование |
| [lab04](lab04/README.md) | Соединения отношений и сложные JOIN |
| [lab05](lab05/README.md) | Кванторы и реляционное деление |
| [lab06](lab06/README.md) | Подзапросы и логика предикатов |
| [lab07](lab07/README.md) | NULL и качество данных |
| [lab08](lab08/README.md) | ER-модель: купоны |
| [lab09](lab09/README.md) | Функциональные зависимости и нормализация |
| [lab11](lab11/README.md) | Представления, CTE и рекурсия |

## Запуск

1. Скачать 9 CSV Olist: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce (Olist, CC BY-NC-SA 4.0). Распаковать в data/olist в корне проекта.
2. Из корня: git init; docker compose -f lab01/docker-compose.yml up -d. Подключение DBeaver: localhost:5433, база olist, student/student.
3. Выполнить lab01/schema.sql. Импортировать CSV в порядке таблиц из import.psql через DBeaver либо выполнить psql -h localhost -U student -d olist -f lab01/import.psql из корня. Затем check.sql.
4. Выполнять остальные SQL по номерам. DDL 8, 9, 11 рассчитан на первый запуск.
5. Фактические результаты приведены в README каждой работы. Включены 10 работ: 1–9 и 11. Работы 10, 12–14 не включены.
