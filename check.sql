-- Проверки на исходных данных seed.sql
BEGIN;
SELECT 'customers' AS table_name, count(*) AS rows FROM customers
UNION ALL
SELECT 'employees' AS table_name, count(*) AS rows FROM employees
UNION ALL
SELECT 'repair_orders' AS table_name, count(*) AS rows FROM repair_orders
UNION ALL
SELECT 'services' AS table_name, count(*) AS rows FROM services
UNION ALL
SELECT 'parts' AS table_name, count(*) AS rows FROM parts
UNION ALL
SELECT 'repair_order_services' AS table_name, count(*) AS rows FROM repair_order_services
UNION ALL
SELECT 'repair_order_parts' AS table_name, count(*) AS rows FROM repair_order_parts;

DO $$
DECLARE
    before_qty integer;
BEGIN
    SELECT quantity_in_stock INTO STRICT before_qty FROM parts WHERE part_id=2;
    BEGIN
        UPDATE customers SET phone=(SELECT phone FROM customers WHERE customer_id=1) WHERE customer_id=2;
        RAISE EXCEPTION 'Ожидалась ошибка 23505';
    EXCEPTION WHEN SQLSTATE '23505' THEN NULL;
    END;
    BEGIN
        UPDATE repair_orders SET customer_id=-1 WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23503';
    EXCEPTION WHEN SQLSTATE '23503' THEN NULL;
    END;
    BEGIN
        UPDATE repair_orders SET employee_id=NULL WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23502';
    EXCEPTION WHEN SQLSTATE '23502' THEN NULL;
    END;
    BEGIN
        UPDATE repair_orders SET status='Ошибка' WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        UPDATE repair_orders SET estimated_cost=-1 WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        UPDATE repair_orders SET completed_at=received_at-interval '1 day' WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        UPDATE repair_orders SET issued_at=received_at WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        UPDATE repair_orders SET issued_at=NULL WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        UPDATE repair_orders SET status='Отменён', issued_at=NULL, cancelled_at=completed_at WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        UPDATE repair_orders SET completed_at=NULL WHERE order_id=13;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        UPDATE parts SET price=-1 WHERE part_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        UPDATE repair_order_services SET quantity=0 WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        UPDATE repair_order_parts SET quantity=0 WHERE order_id=1;
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    BEGIN
        INSERT INTO repair_order_parts(order_id,part_id,quantity,price) VALUES(1,1,1,100);
        RAISE EXCEPTION 'Ожидалась ошибка 23505';
    EXCEPTION WHEN SQLSTATE '23505' THEN NULL;
    END;
    BEGIN
        INSERT INTO repair_order_parts(order_id,part_id,quantity,price) VALUES(1,2,1000,100);
        RAISE EXCEPTION 'Ожидалась ошибка 23514';
    EXCEPTION WHEN SQLSTATE '23514' THEN NULL;
    END;
    IF EXISTS (SELECT FROM repair_order_parts WHERE order_id=1 AND part_id=2)
       OR (SELECT quantity_in_stock FROM parts WHERE part_id=2) <> before_qty THEN
        RAISE EXCEPTION 'Ошибка отката';
    END IF;
    INSERT INTO repair_order_parts(order_id,part_id,quantity,price) VALUES(1,2,2,100);
    UPDATE repair_order_parts SET quantity=3 WHERE order_id=1 AND part_id=2;
    IF (SELECT quantity_in_stock FROM parts WHERE part_id=2) <> before_qty-3 THEN
        RAISE EXCEPTION 'Ошибка списания';
    END IF;
    DELETE FROM repair_order_parts WHERE order_id=1 AND part_id=2;
    IF (SELECT quantity_in_stock FROM parts WHERE part_id=2) <> before_qty THEN
        RAISE EXCEPTION 'Ошибка возврата';
    END IF;
END;
$$;
SELECT '15 expected errors and stock checks passed' AS result;

-- Готовые, но ещё не выданные заказы на конец 15 ноября по Москве.
WITH cutoff AS (SELECT timestamptz '2026-11-16 00:00+03' AS boundary)
SELECT count(*) AS ready_on_2026_11_15
FROM repair_orders CROSS JOIN cutoff
WHERE completed_at < boundary
  AND (issued_at IS NULL OR issued_at >= boundary)
  AND (cancelled_at IS NULL OR cancelled_at >= boundary);
ROLLBACK;
