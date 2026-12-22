-- ДЗ 5. Сотрудник записывает диагноз, переводит заказ в работу
-- и добавляет услугу по цене из справочника. Это одна операция.
-- В pgAdmin откройте одну вкладку Query Tool на тестовой базе из ДЗ 2.
-- Выполняйте выделенные блоки по порядку (F5). А сохраняет изменения.
-- Перед стартом проверьте исходные строки. Для повтора А нужна свежая копия.
-- В результатах ниже порядок столбцов совпадает с SELECT.

-- А1. До операции: 24 | Диагностика | NULL | NULL | NULL | NULL
SELECT o.order_id, o.status, o.diagnosis, s.service_id, s.quantity, s.price
FROM repair_orders AS o
LEFT JOIN repair_order_services AS s ON s.order_id = o.order_id
WHERE o.order_id = 24;

-- А2. Заказ №24, услуга №4 (замена разъёма питания).
BEGIN;
UPDATE repair_orders
SET status = 'В работе', diagnosis = 'Неисправен разъём питания'
WHERE order_id = 24 AND status = 'Диагностика';

INSERT INTO repair_order_services (order_id, service_id, quantity, price)
VALUES (24, 4, 1, (SELECT base_price FROM services WHERE service_id = 4));
COMMIT;

-- А3. После COMMIT: 24 | В работе | Неисправен разъём питания | 4 | 1 | 1250.00
SELECT o.order_id, o.status, o.diagnosis, s.service_id, s.quantity, s.price
FROM repair_orders AS o
LEFT JOIN repair_order_services AS s ON s.order_id = o.order_id
WHERE o.order_id = 24;

-- Б1. Другой заказ. До операции: 25 | Принят | NULL | NULL | NULL | NULL
SELECT o.order_id, o.status, o.diagnosis, s.service_id, s.quantity, s.price
FROM repair_orders AS o
LEFT JOIN repair_order_services AS s ON s.order_id = o.order_id
WHERE o.order_id = 25;

-- Б2. Выполните до конца SELECT и сохраните результат перед Б3.
BEGIN;
UPDATE repair_orders
SET status = 'В работе', diagnosis = 'Неисправен аккумулятор'
WHERE order_id = 25 AND status = 'Принят';

-- Внутри транзакции: 25 | В работе | Неисправен аккумулятор | NULL | NULL | NULL
SELECT o.order_id, o.status, o.diagnosis, s.service_id, s.quantity, s.price
FROM repair_orders AS o
LEFT JOIN repair_order_services AS s ON s.order_id = o.order_id
WHERE o.order_id = 25;

-- Б3. Выполните только INSERT. Для услуги №5 намеренно указано 0 вместо 1.
INSERT INTO repair_order_services (order_id, service_id, quantity, price)
VALUES (25, 5, 0, (SELECT base_price FROM services WHERE service_id = 5));

-- PostgreSQL 17.12, SQLSTATE 23514:
-- ERROR:  new row for relation "repair_order_services" violates check constraint "repair_order_services_quantity_check"
-- DETAIL:  Failing row contains (24, 25, 5, 0, 1500.00).
-- Первое число в DETAIL — автоматически выданный номер позиции, он может отличаться.

-- Б4. После ошибки отдельно выполните следующую команду в той же вкладке.
ROLLBACK;

-- Б5. После ROLLBACK: 25 | Принят | NULL | NULL | NULL | NULL
-- Статус и диагноз вернулись к исходным значениям, услуга не добавлена.
SELECT o.order_id, o.status, o.diagnosis, s.service_id, s.quantity, s.price
FROM repair_orders AS o
LEFT JOIN repair_order_services AS s ON s.order_id = o.order_id
WHERE o.order_id = 25;
