# ДЗ 6. Импорт услуг и отчёт о выдачах

Проверено на PostgreSQL 17.12. Для повтора создайте отдельную пустую учебную базу и один раз выполните в ней [schema.sql](../schema.sql), затем [seed.sql](../seed.sql). Запустите psql из папки hw6 с подключением к этой копии. Выполняйте блоки по очереди с включённым автокоммитом.

## 1. Импорт

В [services.csv](services.csv) после заголовка идут три записи. Первый столбец содержит название услуги, второй — цену в рублях. Разделитель — запятая, кодировка UTF-8. Идентификатор создаётся автоматически, внешних ключей нет.

~~~sql
SELECT count(*) FROM services;
\copy services(service_name, base_price) FROM 'services.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
SELECT count(*) FROM services;
~~~

До импорта было 20 строк, после стало 23. Разница совпала с тремя записями без заголовка. Дополнительно проверил повторный импорт. Ограничение уникальности отклонило дубликат «Чистка системы охлаждения», осталось 23 строки.

Для отдельной проверки сохраните этот текст в bad.csv в UTF-8.

~~~csv
service_name,base_price
Проверка разъёмов,-1.00
~~~

~~~sql
SELECT count(*) FROM services;
\copy services(service_name, base_price) FROM 'bad.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
~~~

~~~text
ERROR:  new row for relation "services" violates check constraint "services_base_price_check"
CONTEXT:  COPY services, line 2: "Проверка разъёмов,-1.00"
~~~

После ошибки отдельно выполните `SELECT count(*) FROM services;`. До и после отказа в таблице 23 строки. Условие `base_price >= 0` исключает отрицательную цену.

## 2. Выгрузка выдач за ноябрь 2026 года

Выполните первый запрос из [reports.sql](../reports.sql), затем команду ниже одной строкой. Для повтора выбран файл repeat.csv, чтобы сохранить исходную выгрузку.

~~~sql
\copy (SELECT DATE_TRUNC('month', o.issued_at AT TIME ZONE 'Europe/Moscow')::date AS month_start, e.employee_id, e.full_name, COUNT(*) AS issued_count FROM repair_orders AS o JOIN employees AS e ON e.employee_id = o.employee_id WHERE o.issued_at >= TIMESTAMPTZ '2026-11-01 00:00+03' AND o.issued_at < TIMESTAMPTZ '2026-12-01 00:00+03' GROUP BY 1, e.employee_id, e.full_name HAVING COUNT(*) >= 3 ORDER BY month_start, e.employee_id) TO 'repeat.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
~~~

В [november.csv](november.csv) и результате SQL совпали названия и порядок столбцов, число строк и значения в обеих строках.

~~~csv
month_start,employee_id,full_name,issued_count
2026-11-01,1,Терентий Овальный,3
2026-11-01,2,Пётр Фомин,3
~~~

## 3. Индекс по дате выдачи

Выполните [index.sql](index.sql) целиком через Query Tool или командой `\i index.sql` в psql. Скрипт добавляет 50 000 заказов за 2025 год к исходным 25 и обновляет статистику. Изначально у заказов есть только индекс первичного ключа по order_id. Между замерами меняется только наличие B-tree индекса по issued_at. В конце ROLLBACK убирает тестовые заказы и индекс. Счётчик идентификаторов при этом продвигается.

| Замер | Доступ к repair_orders | Время выполнения |
| --- | --- | ---: |
| До | Seq Scan | 3,329 мс |
| После | Index Scan using idx_repair_orders_issued_at | 0,050 мс |

В [обоих планах](plans.txt) из 50 025 заказов в диапазон от 1 ноября включительно до 1 декабря исключительно попали 12. После группировки и HAVING остались два сотрудника. Без индекса PostgreSQL просмотрел всю таблицу и отбросил 50 013 заказов. Индекс позволил сразу найти узкий диапазон дат. Время относится к этому запуску и может отличаться при повторе.
