CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY ,
    customer_name VARCHAR(100) NOT NULL ,
    customer_email VARCHAR(100) NOT NULL UNIQUE ,
    customer_phone VARCHAR(15) NOT NULL ,
    customer_address VARCHAR(100) NOT NULL
);

CREATE TABLE customers_log (
    log_id      SERIAL PRIMARY KEY,
    customer_id INT         NOT NULL,
    operation   VARCHAR(15) NOT NULL,
    old_data JSONB ,
    new_data JSONB ,
    changed_by VARCHAR(100) ,
    change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

--Viet function cho trigger
CREATE OR REPLACE FUNCTION insert_customer_log()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT'  THEN
        INSERT INTO customers_log(customer_id, operation, old_data, new_data, changed_by, change_time) VALUES
        (NEW.customer_id, TG_OP, NULL, to_jsonb(NEW), CURRENT_USER, CURRENT_TIMESTAMP);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE'  THEN
        INSERT INTO customers_log(customer_id, operation, old_data, new_data, changed_by, change_time) VALUES
        (NEW.customer_id, TG_OP, to_jsonb(OLD), to_jsonb(NEW), CURRENT_USER, CURRENT_TIMESTAMP);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE'  THEN
        INSERT INTO customers_log(customer_id, operation, old_data, new_data, changed_by, change_time) VALUES
        (OLD.customer_id, TG_OP, to_jsonb(OLD), NULL, CURRENT_USER, current_timestamp);
        RETURN OLD;
    end if;
end;
$$ LANGUAGE plpgsql;

--Tao trigger
CREATE OR REPLACE TRIGGER trg_insert_customer_log
AFTER INSERT OR UPDATE OR DELETE ON customers
FOR EACH ROW
EXECUTE FUNCTION insert_customer_log();

--Them nhan vien
INSERT INTO customers (customer_name, customer_email, customer_phone, customer_address) VALUES
    ('Nguyen Van A', 'a@gmail.com', '0911111111', 'Ha Noi'),
    ('Tran Thi B', 'b@gmail.com', '0922222222', 'Da Nang'),
    ('Le Van C', 'c@gmail.com', '0933333333', 'TP HCM');

--Sua thong tin nhan vien
UPDATE customers
SET customer_phone = '0999999999',
    customer_address = 'Hai Phong'
WHERE customer_id = 1;

--Xoa nhan vien
DELETE FROM customers
WHERE customer_id = 2;

--Kiem tra bang
SELECT * FROM customers;
SELECT * FROM customers_log;

