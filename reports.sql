-- ДЗ 4. Выполнить на данных ДЗ 2. Все даты и время указаны по Москве.

-- 1. У каких сотрудников за ноябрь 2026 выдали не менее трёх принятых ими заказов?
-- Считаем по дате выдачи. Сотрудник в заказе отвечает за приём.
-- Из 12 выдач по сотрудникам №1–5 получаем 3, 3, 2, 2, 2.
-- После HAVING остаются №1 (заказы 1, 6, 11) и №2 (2, 7, 12).
-- На тестовых событиях для №1 проверены обе границы по отдельности:
-- при добавлении 01.11 00:00 итог вырос до 4, при добавлении 01.12 00:00 остался 3.
SELECT DATE_TRUNC('month', o.issued_at AT TIME ZONE 'Europe/Moscow')::date AS month_start,
       e.employee_id, e.full_name, COUNT(*) AS issued_count
FROM repair_orders AS o
JOIN employees AS e ON e.employee_id = o.employee_id
WHERE o.issued_at >= TIMESTAMPTZ '2026-11-01 00:00+03'
  AND o.issued_at <  TIMESTAMPTZ '2026-12-01 00:00+03'
GROUP BY 1, e.employee_id, e.full_name
HAVING COUNT(*) >= 3
ORDER BY month_start, e.employee_id;

-- 2. Какие готовые заказы на конец 15.11.2026 ждали выдачи дольше среднего?
-- Для страницы ДЗ 7 выбираю этот отчёт. Сотрудник увидит, кому напомнить о выдаче.
-- На границе 16.11 00:00 заказ №13 ждёт с 14.11 10:00 (38 ч),
-- №14 с 15.11 10:00 (14 ч). Среднее (38 + 14) / 2 = 26 ч. В итоге только №13.
-- Если заказ выдали позже контрольного дня, на тот момент он ещё ждал выдачи.
WITH cutoff AS (
    SELECT TIMESTAMPTZ '2026-11-16 00:00+03' AS end_at
), waiting AS (
    SELECT o.order_id, o.customer_id, c.end_at - o.completed_at AS wait_time
    FROM repair_orders AS o
    CROSS JOIN cutoff AS c
    WHERE o.completed_at < c.end_at
      AND (o.issued_at IS NULL OR o.issued_at >= c.end_at)
)
SELECT w.order_id, cu.full_name, cu.phone,
       ROUND(EXTRACT(EPOCH FROM w.wait_time) / 3600, 1) AS waiting_hours
FROM waiting AS w
JOIN customers AS cu ON cu.customer_id = w.customer_id
WHERE w.wait_time > (SELECT AVG(wait_time) FROM waiting)
ORDER BY w.wait_time DESC, w.order_id;

-- 3. В каком порядке мастерская принимала и выдавала устройства?
-- 37 событий (25 приёмов и 12 выдач). У №1 приём 01.11 в 10:00,
-- выдача 03.11 в 10:00, одновременно с приёмом №3. Обе строки сохранены.
SELECT received_at AT TIME ZONE 'Europe/Moscow' AS event_time,
       'Приём' AS event_type, order_id
FROM repair_orders
UNION ALL
SELECT issued_at AT TIME ZONE 'Europe/Moscow', 'Выдача', order_id
FROM repair_orders
WHERE issued_at IS NOT NULL
ORDER BY event_time, order_id, event_type;
