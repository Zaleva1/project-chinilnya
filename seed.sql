-- Выполнить один раз сразу после schema.sql в новой базе.
BEGIN;

INSERT INTO customers (full_name, phone, email) VALUES
    ('Иван Петров', '+70000000001', 'client1@example.org'),
    ('Анна Лукина', '+70000000002', 'client2@example.org'),
    ('Алексей Волков', '+70000000003', 'client3@example.org'),
    ('Мария Орлова', '+70000000004', 'client4@example.org'),
    ('Денис Котов', '+70000000005', 'client5@example.org'),
    ('Ольга Соколова', '+70000000006', 'client6@example.org'),
    ('Павел Шаров', '+70000000007', 'client7@example.org'),
    ('Елена Макова', '+70000000008', 'client8@example.org'),
    ('Игорь Белов', '+70000000009', 'client9@example.org'),
    ('Вера Синина', '+70000000010', 'client10@example.org'),
    ('Сергей Львов', '+70000000011', 'client11@example.org'),
    ('Антон Бобров', '+70000000012', 'client12@example.org'),
    ('Дарья Лисина', '+70000000013', 'client13@example.org'),
    ('Нина Попова', '+70000000014', 'client14@example.org'),
    ('Алла Зуева', '+70000000015', 'client15@example.org'),
    ('Вадим Морозов', '+70000000016', 'client16@example.org'),
    ('Виктор Жуков', '+70000000017', 'client17@example.org'),
    ('Инна Козлова', '+70000000018', 'client18@example.org'),
    ('Роман Смирнов', '+70000000019', 'client19@example.org'),
    ('Лев Рябов', '+70000000020', 'client20@example.org');

INSERT INTO employees (full_name, position) VALUES
    ('Терентий Овальный', 'Приёмщик'),
    ('Пётр Фомин', 'Приёмщик'),
    ('Василий Носов', 'Приёмщик'),
    ('Яна Шилова', 'Приёмщик'),
    ('Егор Макаров', 'Приёмщик'),
    ('Олег Громов', 'Мастер'),
    ('Лидия Новикова', 'Мастер'),
    ('Яков Белкин', 'Мастер'),
    ('Михаил Гусев', 'Мастер'),
    ('Андрей Лебедев', 'Мастер'),
    ('Зоя Власова', 'Мастер'),
    ('Оксана Лапина', 'Мастер'),
    ('Никита Марков', 'Мастер'),
    ('Иван Лукин', 'Мастер'),
    ('Виктор Цойкин', 'Мастер'),
    ('Алина Русова', 'Мастер'),
    ('Тамара Ежова', 'Мастер'),
    ('Семён Фролов', 'Мастер'),
    ('Кира Алексеева', 'Мастер'),
    ('Юрий Ветров', 'Мастер');

INSERT INTO parts (part_name, price, quantity_in_stock) VALUES
    ('Клавиатура', 1400, 10),
    ('Матрица', 5400, 10),
    ('Вентилятор', 800, 10),
    ('Разъём питания', 250, 10),
    ('Аккумулятор', 3000, 10),
    ('Тачпад', 950, 10),
    ('Шлейф экрана', 500, 10),
    ('Динамик', 450, 10),
    ('Микрофон', 300, 10),
    ('Камера', 860, 10),
    ('Петля', 400, 10),
    ('Крышка', 1750, 10),
    ('Плата питания', 2500, 10),
    ('Антенна', 340, 10),
    ('Модуль Wi-Fi', 900, 10),
    ('Накопитель SSD', 4100, 10),
    ('Модуль памяти', 2300, 10),
    ('Радиатор', 760, 10),
    ('Кнопка питания', 190, 10),
    ('Порт USB', 150, 10);

INSERT INTO services (service_name, base_price) VALUES
    ('Замена клавиатуры', 500),
    ('Замена матрицы', 750),
    ('Замена вентилятора', 1000),
    ('Замена разъёма питания', 1250),
    ('Замена аккумулятора', 1500),
    ('Замена тачпада', 500),
    ('Замена шлейфа экрана', 750),
    ('Замена динамика', 1000),
    ('Замена микрофона', 1250),
    ('Замена камеры', 1500),
    ('Замена петли', 500),
    ('Замена крышки', 750),
    ('Замена платы питания', 1000),
    ('Замена антенны', 1250),
    ('Замена модуля Wi-Fi', 1500),
    ('Замена накопителя SSD', 500),
    ('Замена модуля памяти', 750),
    ('Замена радиатора', 1000),
    ('Замена кнопки питания', 1250),
    ('Замена порта USB', 1500);

WITH examples AS (
    SELECT i, 1 + (i-1)%20 AS item,
           timestamptz '2026-11-01 10:00+03' + (i-1)*interval '1 day' AS received,
           CASE WHEN i <= 12 THEN 'Выдан' WHEN i <= 18 THEN 'Готов'
                WHEN i <= 22 THEN 'В работе' WHEN i = 23 THEN 'Отменён'
                WHEN i = 24 THEN 'Диагностика' ELSE 'Принят' END AS state
    FROM generate_series(1,25) AS g(i)
)
INSERT INTO repair_orders (customer_id, employee_id, device_type, brand, serial_number,
    status, problem_description, diagnosis, received_at, completed_at, issued_at, cancelled_at)
SELECT item, 1+(i-1)%5, 'Ноутбук', (ARRAY['Lenovo','Asus','Dell','Acer','HP'])[1+(i-1)%5],
       'TEST-' || i, state, 'Не работает компонент «' || part_name || '»',
       CASE WHEN i <= 22 THEN service_name END, received,
       CASE WHEN i <= 18 THEN received + interval '1 day' END,
       CASE WHEN i <= 12 THEN received + interval '2 days' END,
       CASE WHEN i = 23 THEN received + interval '3 hours' END
FROM examples JOIN parts ON part_id = item JOIN services ON service_id = item
ORDER BY i;

INSERT INTO repair_order_services (order_id, service_id, quantity, price)
SELECT order_id, service_id, 1, base_price
FROM repair_orders JOIN services ON service_id = 1 + (order_id-1)%20
WHERE status IN ('В работе','Готов','Выдан');

INSERT INTO repair_order_parts (order_id, part_id, quantity, price)
SELECT order_id, part_id, 1, price
FROM repair_orders JOIN parts ON part_id = 1 + (order_id-1)%20
WHERE status IN ('В работе','Готов','Выдан');

COMMIT;
