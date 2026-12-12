-- SQL practice dataset (shop). Run in a throwaway database, NOT in an OmniCore service database.
-- UNTESTED: written without a Postgres server; if it errors, paste the error to the mentor.
-- Deterministic: setseed makes random() repeat, so everyone gets the same data on the same Postgres version.
DROP SCHEMA IF EXISTS practice CASCADE;
CREATE SCHEMA practice;
SET search_path = practice;
SELECT setseed(0.42);

CREATE TABLE customers (
  id int PRIMARY KEY, name text NOT NULL, email text, city text NOT NULL,
  tier text NOT NULL, created_at timestamptz NOT NULL);
CREATE TABLE products (
  id int PRIMARY KEY, name text NOT NULL, category text NOT NULL, price numeric(10,2) NOT NULL);
CREATE TABLE orders (
  id int PRIMARY KEY, customer_id int NOT NULL, status text NOT NULL,
  created_at timestamptz NOT NULL, total numeric(12,2));
CREATE TABLE order_items (
  id int PRIMARY KEY, order_id int NOT NULL, product_id int NOT NULL,
  qty int NOT NULL, unit_price numeric(10,2) NOT NULL);
CREATE TABLE events (
  id int PRIMARY KEY, customer_id int NOT NULL, event_type text NOT NULL, created_at timestamptz NOT NULL);

-- 10,000 customers; every 17th has no email (NULL on purpose)
INSERT INTO customers
SELECT g, 'Customer ' || g,
       CASE WHEN g % 17 = 0 THEN NULL ELSE 'c' || g || '@example.test' END,
       (ARRAY['HCMC','Hanoi','Da Nang','Can Tho','Hai Phong'])[1 + g % 5],
       (ARRAY['free','pro','enterprise'])[1 + g % 3],
       timestamptz '2026-12-01' - (random() * 730) * interval '1 day'
FROM generate_series(1, 10000) g;

-- 210 products; ids 201-210 are never sold (for anti-join questions)
INSERT INTO products
SELECT g, 'Product ' || g,
       (ARRAY['books','tools','toys','food','garden','sport','music','home'])[1 + g % 8],
       round((5 + random() * 495)::numeric, 2)
FROM generate_series(1, 210) g;

-- 150,000 orders; only customers 1..9500 order (500 customers never ordered, on purpose)
INSERT INTO orders (id, customer_id, status, created_at)
SELECT g, 1 + floor(random() * 9500)::int,
       CASE WHEN r < 0.70 THEN 'paid' WHEN r < 0.85 THEN 'shipped' WHEN r < 0.95 THEN 'cancelled' ELSE 'refunded' END,
       timestamptz '2026-12-01' - (random() * 730) * interval '1 day'
FROM (SELECT g, random() AS r FROM generate_series(1, 150000) g) s;

-- 1 to 4 items per order (about 375,000 rows), products 1..200 only
INSERT INTO order_items (id, order_id, product_id, qty, unit_price)
SELECT row_number() OVER (), x.order_id, p.id, x.qty, p.price
FROM (
  SELECT o.id AS order_id, 1 + floor(random() * 200)::int AS pid, 1 + floor(random() * 5)::int AS qty
  FROM orders o CROSS JOIN LATERAL generate_series(1, 1 + (o.id % 4)) k
) x
JOIN products p ON p.id = x.pid;

UPDATE orders o SET total = s.t
FROM (SELECT order_id, sum(qty * unit_price) AS t FROM order_items GROUP BY order_id) s
WHERE s.order_id = o.id;

-- 200,000 events
INSERT INTO events
SELECT g, 1 + floor(random() * 10000)::int,
       (ARRAY['login','view','add_to_cart','checkout','logout'])[1 + floor(random() * 5)::int],
       timestamptz '2026-12-01' - (random() * 365) * interval '1 day'
FROM generate_series(1, 200000) g;

-- foreign keys AFTER load. Postgres does NOT create indexes for FKs: that is the point of the index questions.
ALTER TABLE orders      ADD FOREIGN KEY (customer_id) REFERENCES customers(id);
ALTER TABLE order_items ADD FOREIGN KEY (order_id)    REFERENCES orders(id);
ALTER TABLE order_items ADD FOREIGN KEY (product_id)  REFERENCES products(id);
ALTER TABLE events      ADD FOREIGN KEY (customer_id) REFERENCES customers(id);
ANALYZE;

SELECT 'customers' t, count(*) FROM customers UNION ALL SELECT 'products', count(*) FROM products
UNION ALL SELECT 'orders', count(*) FROM orders UNION ALL SELECT 'order_items', count(*) FROM order_items
UNION ALL SELECT 'events', count(*) FROM events;
