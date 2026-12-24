-- 1. Для страницы в ДЗ 7 возьму этот список последних заказов.
-- Приёмщику нужны номер, дата, клиент, телефон, техника и статус.
-- Лимит 10. Ожидаю заказы от 25 до 16 в порядке убывания даты приёма.
SELECT o.order_id, o.received_at, c.full_name, c.phone,
       o.device_type, o.brand, o.status
FROM repair_orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
ORDER BY o.received_at DESC, o.order_id DESC
LIMIT 10;

-- 2. Приёмщик ищет заказы по части названия марки и статусу.
-- Первый запуск с 'len' и 'Готов' должен показать Lenovo №16.
-- Для второго замените 'Готов' на 'Выдан'. Ожидаю №1, 6 и 11.
SELECT order_id, brand, serial_number, status, received_at
FROM repair_orders
WHERE brand ILIKE '%len%'
  AND status = 'Готов'
ORDER BY order_id;

-- 3. Сколько времени прошло от приёма до окончания ремонта?
-- Для незавершённых заказов считаем до 25 ноября 2026 года, 10:00 по Москве.
-- №13 завершён через 24 часа, №19 ещё в работе, прошло 144 часа.
-- Приёмщик видит обе исходные даты, длительность в часах и пояснение.
SELECT order_id, status, received_at, completed_at,
       ROUND(EXTRACT(EPOCH FROM (
           COALESCE(completed_at, TIMESTAMPTZ '2026-11-25 10:00+03') - received_at
       )) / 3600, 1) AS hours_elapsed,
       CASE
           WHEN completed_at IS NULL THEN 'Ремонт продолжается'
           WHEN issued_at IS NULL THEN 'Можно выдавать'
           ELSE 'Клиент забрал устройство'
       END AS employee_status
FROM repair_orders
WHERE order_id IN (13, 19)
ORDER BY order_id;
