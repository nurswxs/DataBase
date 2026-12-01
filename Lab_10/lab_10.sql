-- 3. Practical Tasks
-- 3.1 Setup: Create Test Database
BEGIN;

CREATE SCHEMA IF NOT EXISTS lab10;
SET search_path TO lab10;

CREATE TABLE IF NOT EXISTS accounts (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    balance DECIMAL(10, 2) DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    shop VARCHAR(100) NOT NULL,
    product VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);

TRUNCATE TABLE accounts, products RESTART IDENTITY;

INSERT INTO accounts (name, balance)
VALUES
    ('Alice', 1000.00),
    ('Bob', 500.00),
    ('Wally', 750.00);

INSERT INTO products (shop, product, price)
VALUES
    ('Joe''s Shop', 'Coke', 2.50),
    ('Joe''s Shop', 'Pepsi', 3.00);

COMMIT;

SELECT * FROM accounts ORDER BY id;
SELECT * FROM products ORDER BY id;
-- 3.2 Task 1: Basic Transaction with COMMIT
BEGIN;

UPDATE accounts
SET balance = balance - 100.00
WHERE name = 'Alice';

UPDATE accounts
SET balance = balance + 100.00
WHERE name = 'Bob';

COMMIT;

SELECT name, balance FROM accounts ORDER BY id;
-- 3.3 Task 2: Using ROLLBACK
BEGIN;

UPDATE accounts
SET balance = balance - 500.00
WHERE name = 'Alice';

SELECT name, balance FROM accounts WHERE name = 'Alice';

ROLLBACK;

SELECT name, balance FROM accounts WHERE name = 'Alice';
-- 3.4 Task 3: Working with SAVEPOINT
BEGIN;

UPDATE accounts
SET balance = balance - 100.00
WHERE name = 'Alice';

SAVEPOINT my_savepoint;

UPDATE accounts
SET balance = balance + 100.00
WHERE name = 'Bob';

SELECT name, balance FROM accounts ORDER BY id;

ROLLBACK TO SAVEPOINT my_savepoint;

UPDATE accounts
SET balance = balance + 100.00
WHERE name = 'Wally';

COMMIT;

SELECT name, balance FROM accounts ORDER BY id;
-- 3.5 Task 4: Isolation Level Demonstration
SET search_path TO lab10;

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT product, price
FROM products
WHERE shop = 'Joe''s Shop'
ORDER BY id;

BEGIN;
DELETE FROM products
WHERE shop = 'Joe''s Shop';
INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Fanta', 3.50);
COMMIT;

SELECT product, price
FROM products
WHERE shop = 'Joe''s Shop'
ORDER BY id;
COMMIT;

BEGIN;
DELETE FROM products
WHERE shop = 'Joe''s Shop';
INSERT INTO products (shop, product, price)
VALUES
    ('Joe''s Shop', 'Coke', 2.50),
    ('Joe''s Shop', 'Pepsi', 3.00);
COMMIT;

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT product, price
FROM products
WHERE shop = 'Joe''s Shop'
ORDER BY id;

BEGIN;
DELETE FROM products
WHERE shop = 'Joe''s Shop';
INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Fanta', 3.50);
COMMIT;

SELECT product, price
FROM products
WHERE shop = 'Joe''s Shop'
ORDER BY id;
COMMIT;
-- 3.6 Task 5: Phantom Read Demonstration
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT MAX(price) AS max_price, MIN(price) AS min_price
FROM products
WHERE shop = 'Joe''s Shop';

BEGIN;
INSERT INTO products (shop, product, price)
VALUES ('Joe''s Shop', 'Sprite', 4.00);
COMMIT;

SELECT MAX(price) AS max_price, MIN(price) AS min_price
FROM products
WHERE shop = 'Joe''s Shop';
COMMIT;
SELECT MAX(price) AS max_price, MIN(price) AS min_price
FROM products
WHERE shop = 'Joe''s Shop';
-- 3.7 Task 6: Dirty Read Demonstration
BEGIN TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SELECT product, price
FROM products
WHERE shop = 'Joe''s Shop'
ORDER BY id;

BEGIN;
UPDATE products
SET price = 99.99
WHERE shop = 'Joe''s Shop' AND product = 'Fanta';
SELECT product, price
FROM products
WHERE shop = 'Joe''s Shop' AND product = 'Fanta';

SELECT product, price
FROM products
WHERE shop = 'Joe''s Shop'
ORDER BY id;

ROLLBACK;

SELECT product, price
FROM products
WHERE shop = 'Joe''s Shop'
ORDER BY id;
COMMIT;

