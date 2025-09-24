USE ecommerce_db;

-- 1) INSERT examples
-- Full row insert
INSERT INTO users (first_name, last_name, email, password_hash, phone)
VALUES ('Alice', 'Smith', 'alice@example.com', 'hashedpass123', '9991112222');

-- Insert with NULL (phone unknown)
INSERT INTO users (first_name, last_name, email, password_hash, phone)
VALUES ('Bob', 'Johnson', 'bob@example.com', 'hashedpass456', NULL);

-- Partial insert (omit last_name -> becomes NULL)
INSERT INTO users (first_name, email, password_hash)
VALUES ('Charlie', 'charlie@example.com', 'hashedpass789');

-- Insert product rows
INSERT INTO products (name, description, price, sku)
VALUES 
('USB Cable', '1m USB-C to USB-A', 199.00, 'SKU-USB-001'),
('Wireless Mouse', 'Ergonomic mouse', 599.00, 'SKU-MOU-001');

-- 2) INSERT using SELECT (e.g. clone products into cart_items for testing)
INSERT INTO cart_items (user_id, product_id, quantity)
SELECT u.user_id, p.product_id, 2
FROM users u
JOIN products p ON p.name = 'USB Cable'
WHERE u.first_name = 'Alice';

-- 3) UPDATE examples
-- Update one user’s phone
UPDATE users SET phone = '7770001111' WHERE first_name = 'Bob';

UPDATE users 
SET phone = '7770001111' 
WHERE user_id = 2;

-- Bulk update: increase all product prices below 500 by 10%
UPDATE products
SET price = price * 1.10
WHERE price < 500;

-- Conditional update with CASE
UPDATE users
SET last_name = CASE
  WHEN first_name = 'Alice' THEN 'Williams'
  WHEN first_name = 'Charlie' THEN 'Brown'
  ELSE last_name
END;

-- 4) NULL handling
SELECT * FROM users WHERE phone IS NULL;   -- show missing phone numbers
SELECT * FROM users WHERE phone IS NOT NULL;

-- 5) DELETE + ON DELETE CASCADE demo
-- Create an order for Alice
INSERT INTO orders (user_id, status, total_amount)
SELECT user_id, 'pending', 798.00 FROM users WHERE first_name = 'Alice';

-- Add order item
INSERT INTO order_items (order_id, product_id, unit_price, quantity, subtotal)
SELECT o.order_id, p.product_id, p.price, 1, p.price
FROM orders o
JOIN products p ON p.name = 'USB Cable'
WHERE o.user_id = (SELECT user_id FROM users WHERE first_name = 'Alice')
LIMIT 1;

-- Now delete Alice → her orders & order_items should cascade
DELETE FROM users WHERE first_name = 'Alice';

-- 6) Transactions + rollback
START TRANSACTION;
  DELETE FROM products WHERE name = 'Wireless Mouse';
ROLLBACK;

-- 7) Partial insert
INSERT INTO products (name, sku) VALUES ('Laptop Stand', 'SKU-LAP-001');
