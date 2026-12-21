BEGIN;

CREATE TABLE customers (
    customer_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name varchar(150) NOT NULL,
    phone varchar(30) NOT NULL UNIQUE,
    email varchar(254)
);

CREATE TABLE employees (
    employee_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name varchar(150) NOT NULL,
    position varchar(100) NOT NULL,
    phone varchar(30)
);

CREATE TABLE repair_orders (
    order_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customers,
    employee_id integer NOT NULL REFERENCES employees,
    device_type varchar(100) NOT NULL,
    brand varchar(100) NOT NULL,
    model varchar(100),
    serial_number varchar(100),
    status varchar(20) NOT NULL DEFAULT 'Принят'
        CHECK (status IN ('Принят','Диагностика','В работе','Готов','Выдан','Отменён')),
    problem_description text NOT NULL,
    diagnosis text,
    received_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    issued_at timestamptz,
    cancelled_at timestamptz,
    estimated_cost numeric(12,2) CHECK (estimated_cost >= 0),
    notes text,
    CHECK (completed_at >= received_at),
    CHECK (issued_at >= completed_at),
    CHECK (cancelled_at >= received_at),
    CHECK (cancelled_at >= completed_at),
    CHECK (status NOT IN ('Готов','Выдан') OR completed_at IS NOT NULL),
    CHECK (completed_at IS NULL OR status IN ('Готов','Выдан','Отменён')),
    CHECK ((status = 'Выдан') = (issued_at IS NOT NULL)),
    CHECK ((status = 'Отменён') = (cancelled_at IS NOT NULL))
);

CREATE TABLE services (
    service_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_name varchar(150) NOT NULL UNIQUE,
    description text,
    base_price numeric(12,2) NOT NULL CHECK (base_price >= 0)
);

CREATE TABLE parts (
    part_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    part_name varchar(150) NOT NULL,
    part_description text,
    price numeric(12,2) NOT NULL CHECK (price >= 0),
    quantity_in_stock integer NOT NULL CHECK (quantity_in_stock >= 0)
);

CREATE TABLE repair_order_services (
    order_service_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id integer NOT NULL REFERENCES repair_orders,
    service_id integer NOT NULL REFERENCES services,
    quantity integer NOT NULL CHECK (quantity > 0),
    price numeric(12,2) NOT NULL CHECK (price >= 0),
    UNIQUE (order_id, service_id)
);

CREATE TABLE repair_order_parts (
    order_part_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id integer NOT NULL REFERENCES repair_orders,
    part_id integer NOT NULL REFERENCES parts,
    quantity integer NOT NULL CHECK (quantity > 0),
    price numeric(12,2) NOT NULL CHECK (price >= 0),
    UNIQUE (order_id, part_id)
);

-- При исправлении строки возвращаем прежнее количество и списываем новое.
CREATE FUNCTION adjust_stock() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP <> 'INSERT' THEN
        UPDATE parts SET quantity_in_stock = quantity_in_stock + OLD.quantity
        WHERE part_id = OLD.part_id;
    END IF;
    IF TG_OP <> 'DELETE' THEN
        -- CHECK на остаток отменяет всю операцию при нехватке деталей.
        UPDATE parts SET quantity_in_stock = quantity_in_stock - NEW.quantity
        WHERE part_id = NEW.part_id;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER order_stock
AFTER INSERT OR UPDATE OR DELETE ON repair_order_parts
FOR EACH ROW EXECUTE FUNCTION adjust_stock();

CREATE FUNCTION prevent_cancel_issued() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.status = 'Выдан' AND NEW.status <> 'Выдан' THEN
        RAISE EXCEPTION 'Заказ уже выдан' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER issued_status
BEFORE UPDATE ON repair_orders
FOR EACH ROW EXECUTE FUNCTION prevent_cancel_issued();

COMMIT;
