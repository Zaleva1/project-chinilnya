BEGIN;
SET LOCAL TIME ZONE 'Europe/Moscow';

-- 50 000 выданных заказов за 2025 год. Ноябрь 2026 года не меняется.
INSERT INTO repair_orders (customer_id, employee_id, device_type, brand,
    status, problem_description, received_at, completed_at, issued_at)
SELECT 1, 1, 'Ноутбук', 'Lenovo', 'Выдан', 'Тест индекса',
       t, t + INTERVAL '1 day', t + INTERVAL '2 days'
FROM (
    SELECT TIMESTAMPTZ '2025-01-01 10:00+03' + i * INTERVAL '10 minutes' AS t
    FROM generate_series(0, 49999) AS g(i)
) AS sample;

ANALYZE repair_orders;
ANALYZE employees;
SELECT count(*) AS total FROM repair_orders;
SELECT indexdef FROM pg_indexes WHERE schemaname = 'public' AND tablename = 'repair_orders';

EXPLAIN ANALYZE
SELECT DATE_TRUNC('month', o.issued_at AT TIME ZONE 'Europe/Moscow')::date AS month_start,
       e.employee_id, e.full_name, COUNT(*) AS issued_count
FROM repair_orders AS o
JOIN employees AS e ON e.employee_id = o.employee_id
WHERE o.issued_at >= TIMESTAMPTZ '2026-11-01 00:00+03'
  AND o.issued_at <  TIMESTAMPTZ '2026-12-01 00:00+03'
GROUP BY 1, e.employee_id, e.full_name
HAVING COUNT(*) >= 3
ORDER BY month_start, e.employee_id;

CREATE INDEX idx_repair_orders_issued_at ON repair_orders (issued_at);

EXPLAIN ANALYZE
SELECT DATE_TRUNC('month', o.issued_at AT TIME ZONE 'Europe/Moscow')::date AS month_start,
       e.employee_id, e.full_name, COUNT(*) AS issued_count
FROM repair_orders AS o
JOIN employees AS e ON e.employee_id = o.employee_id
WHERE o.issued_at >= TIMESTAMPTZ '2026-11-01 00:00+03'
  AND o.issued_at <  TIMESTAMPTZ '2026-12-01 00:00+03'
GROUP BY 1, e.employee_id, e.full_name
HAVING COUNT(*) >= 3
ORDER BY month_start, e.employee_id;

-- Убираем тестовые заказы и индекс. Счётчик identity не откатывается.
ROLLBACK;
