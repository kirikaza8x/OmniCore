-- MENTOR KEY. Owner: do not open before you answered the question.
-- UNTESTED (no Postgres server was available when written). No expected numbers: run it on the same data and compare.
SET search_path = practice;

-- 1
SELECT id, name, created_at FROM customers WHERE city = 'Hanoi' ORDER BY created_at DESC LIMIT 10;
-- 2: NULL = NULL is unknown, never true -> 0 rows. Correct: IS NULL.
SELECT count(*) FROM customers WHERE email IS NULL;   -- (email = NULL returns 0)
-- 3
SELECT id, total FROM orders WHERE created_at >= '2026-01-01' AND created_at < '2027-01-01'
  AND status IN ('paid','shipped') AND total > 500 ORDER BY total ASC LIMIT 20;
-- 4
SELECT category, count(*) FROM products GROUP BY 1 ORDER BY 1;
-- 5: <> drops NULL emails (unknown). Correct:
SELECT count(*) FROM customers WHERE email IS DISTINCT FROM 'c18@example.test';  -- = 9999
-- 6
SELECT status, count(*) FROM orders GROUP BY 1 ORDER BY 2 DESC;
-- 7
SELECT o.id, c.name, o.total FROM orders o JOIN customers c ON c.id = o.customer_id ORDER BY o.id LIMIT 20;
-- 8: three ways, same count (500 expected by design)
SELECT count(*) FROM customers c LEFT JOIN orders o ON o.customer_id = c.id WHERE o.id IS NULL;
SELECT count(*) FROM customers c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);
SELECT count(*) FROM customers c WHERE c.id NOT IN (SELECT customer_id FROM orders);
-- trap: NOT IN with a NULL in the subquery returns no rows at all
SELECT 1 WHERE 5 NOT IN (VALUES (1), (NULL));   -- 0 rows
-- 9
SELECT p.id, p.name FROM products p WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.product_id = p.id);  -- ids 201-210
-- 10
SELECT p.category, sum(i.qty * i.unit_price) AS revenue
FROM order_items i JOIN orders o ON o.id = i.order_id JOIN products p ON p.id = i.product_id
WHERE o.status = 'paid' GROUP BY 1 ORDER BY 2 DESC;
-- 11
SELECT c.id, c.name, sum(o.total) AS spend FROM customers c JOIN orders o ON o.customer_id = c.id
WHERE o.status = 'paid' GROUP BY c.id, c.name ORDER BY spend DESC LIMIT 10;
-- 12: WHERE filters rows before grouping, HAVING filters groups after aggregation
SELECT customer_id, count(*) FROM orders GROUP BY 1 HAVING count(*) > 20 ORDER BY 2 DESC;
-- 13: WHERE on the right table turns the LEFT JOIN into an inner join. Keep unmatched rows: filter in ON.
SELECT count(DISTINCT c.id) FROM customers c LEFT JOIN orders o ON o.customer_id = c.id WHERE o.status = 'paid';
SELECT count(DISTINCT c.id) FROM customers c LEFT JOIN orders o ON o.customer_id = c.id AND o.status = 'paid';  -- 10000
-- 14: count(*) = one row per order plus one per never-ordered customer; count(DISTINCT c.id) = 10000; count(o.id) = number of orders (NULLs not counted)
SELECT count(*), count(DISTINCT c.id), count(o.id) FROM customers c LEFT JOIN orders o ON o.customer_id = c.id;
-- 15
SELECT date_trunc('month', created_at) AS month, sum(total) FROM orders
WHERE status = 'paid' AND created_at >= '2026-01-01' AND created_at < '2027-01-01' GROUP BY 1 ORDER BY 1;
-- 16: join fans out each order to its item rows, so o.total is summed once per item
SELECT sum(total) FROM orders;
SELECT sum(qty * unit_price) FROM order_items;       -- same figure
-- 17
WITH spend AS (SELECT customer_id, sum(total) AS s FROM orders WHERE status = 'paid' GROUP BY 1)
SELECT customer_id, s FROM spend WHERE s > (SELECT avg(s) FROM spend) ORDER BY s DESC LIMIT 20;
-- 18
SELECT o.id, o.customer_id, o.total FROM orders o
WHERE o.total > (SELECT avg(o2.total) FROM orders o2 WHERE o2.customer_id = o.customer_id) ORDER BY o.id LIMIT 20;
-- window version: avg(total) OVER (PARTITION BY customer_id) in a subquery, then filter; one pass instead of one subquery per row
-- 19
SELECT * FROM (SELECT o.*, row_number() OVER (PARTITION BY customer_id ORDER BY created_at DESC, id DESC) AS rn FROM orders o) t
WHERE rn = 1 ORDER BY customer_id LIMIT 20;
-- 20
WITH r AS (SELECT p.category, p.id, sum(i.qty * i.unit_price) AS rev FROM order_items i JOIN products p ON p.id = i.product_id GROUP BY 1, 2),
     k AS (SELECT *, rank() OVER (PARTITION BY category ORDER BY rev DESC) AS rk FROM r)
SELECT * FROM k WHERE rk <= 3 ORDER BY category, rk;
-- 21 (::date uses the session time zone, mention it)
SELECT d, rev, sum(rev) OVER (ORDER BY d) AS running FROM
 (SELECT created_at::date AS d, sum(total) AS rev FROM orders
  WHERE status = 'paid' AND created_at >= '2026-11-01' AND created_at < '2026-12-01' GROUP BY 1) t ORDER BY d;
-- 22
WITH g AS (SELECT created_at - lag(created_at) OVER (PARTITION BY customer_id ORDER BY created_at) AS gap FROM orders)
SELECT avg(gap) FROM g WHERE gap IS NOT NULL;
-- 23: row_number is unique, rank leaves gaps after ties, dense_rank does not
SELECT customer_id, count(*) AS n,
       row_number() OVER (ORDER BY count(*) DESC), rank() OVER (ORDER BY count(*) DESC), dense_rank() OVER (ORDER BY count(*) DESC)
FROM orders GROUP BY 1 ORDER BY n DESC LIMIT 30;
-- 24
SELECT p.category, sum(i.qty * i.unit_price) AS rev,
       round(100 * sum(i.qty * i.unit_price) / sum(sum(i.qty * i.unit_price)) OVER (), 1) AS pct
FROM order_items i JOIN products p ON p.id = i.product_id GROUP BY 1 ORDER BY 2 DESC;
-- 25: expect Seq Scan on orders, large "Rows Removed by Filter"
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE customer_id = 4242;
-- 26: Postgres does not index foreign keys automatically (it does index PK/UNIQUE)
CREATE INDEX idx_orders_customer ON orders (customer_id); ANALYZE orders;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE customer_id = 4242;   -- Index/Bitmap scan
-- 27: equality column first, then the range/sort column, matching ORDER BY direction
CREATE INDEX idx_orders_status_created ON orders (status, created_at DESC);
EXPLAIN (ANALYZE) SELECT * FROM orders WHERE status = 'paid' AND created_at >= '2026-06-01' ORDER BY created_at DESC LIMIT 50;
-- 28: function on the column hides it from the index; use a range
CREATE INDEX idx_orders_created ON orders (created_at);
EXPLAIN SELECT * FROM orders WHERE date_trunc('day', created_at) = '2026-06-01';
EXPLAIN SELECT * FROM orders WHERE created_at >= '2026-06-01' AND created_at < '2026-06-02';
-- 29: prefix LIKE can use a B-tree only with text_pattern_ops (or C collation); %suffix needs trigram GIN
CREATE INDEX idx_cust_email_prefix ON customers (email text_pattern_ops);
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_cust_email_trgm ON customers USING gin (email gin_trgm_ops);
EXPLAIN SELECT * FROM customers WHERE email LIKE 'c42%';
EXPLAIN SELECT * FROM customers WHERE email LIKE '%@example.test';
-- 30: OFFSET reads and discards 100000 rows; keyset seeks. Replace the literals with the last row of the previous page.
CREATE INDEX idx_orders_created_id ON orders (created_at DESC, id DESC);
EXPLAIN (ANALYZE) SELECT * FROM orders ORDER BY created_at DESC, id DESC OFFSET 100000 LIMIT 20;
EXPLAIN (ANALYZE) SELECT * FROM orders WHERE (created_at, id) < ('2025-01-01', 75000) ORDER BY created_at DESC, id DESC LIMIT 20;
-- 31: look for "rows=" vs "actual rows=" far apart; ANALYZE refreshes the planner statistics (after bulk loads, stale stats cause bad plans)
-- 32: compare \timing on the same batch before/after: more indexes = slower writes and more disk
-- INSERT INTO events SELECT 200000 + g, 1 + (g % 10000), 'view', now() FROM generate_series(1, 20000) g;
-- 33: possible findings: status is free text (no CHECK/enum), FKs not indexed, nullable email without a rule, no uniqueness on email, totals denormalised (orders.total can drift from items)
ALTER TABLE orders ADD CONSTRAINT orders_status_chk CHECK (status IN ('paid','shipped','cancelled','refunded'));
-- INSERT INTO orders (id, customer_id, status, created_at) VALUES (999999, 1, 'bogus', now());   -- fails
-- 34: session A and B: BEGIN; SELECT n FROM counters WHERE id=1;  both compute n+1 and UPDATE -> one write lost.
-- fixes: UPDATE counters SET n = n + 1 WHERE id = 1;   or   SELECT ... FOR UPDATE inside the transaction
-- CREATE TABLE practice.counters (id int primary key, n int); INSERT INTO practice.counters VALUES (1, 0);
-- 35: A: BEGIN; UPDATE counters SET n=n+1 WHERE id=1;  B: BEGIN; UPDATE other row;  A: update B's row (waits);  B: update A's row -> ERROR: deadlock detected. Avoid: lock rows in a consistent order.
-- 36: READ COMMITTED: B reads, A commits a change, B reads again and sees it. REPEATABLE READ (BEGIN ISOLATION LEVEL REPEATABLE READ): B keeps its snapshot.
-- 37: "current transaction is aborted, commands ignored until end of transaction block"; need ROLLBACK (or ROLLBACK TO SAVEPOINT).
