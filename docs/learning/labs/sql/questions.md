# SQL questions (schema `practice`: customers, products, orders, order_items, events)

Rules: write it yourself, run it, paste query + output (trimmed) in `docs/learning/notes/sql-practice.md`. Where it says "explain", write 2-3 lines in your own words. T = trap question (the obvious answer is wrong or misleading).

## A. Basics (SQ1)
1. List 10 customers from Hanoi, newest first: id, name, created_at.
2. How many customers have no email? **T** Also run `WHERE email = NULL` and explain why it returns what it returns.
3. Orders created in 2026 with status paid or shipped and total over 500: the 20 cheapest. (Write the date filter so it could use an index.)
4. Number of products per category, alphabetical.
5. **T** Count customers whose email is not `'c18@example.test'`. The number is not 9999. Why, and what is the correct count of "everyone except that one"?
6. Orders per status, biggest first.

## B. Joins and aggregates (SQ2, SQ3)
7. First 20 orders (by id) with the customer's name.
8. Customers who never ordered, three ways: LEFT JOIN ... IS NULL, NOT EXISTS, NOT IN. **T** When does NOT IN silently return nothing? Prove it with a tiny example table.
9. Products that were never sold.
10. Revenue per product category from paid orders (use order_items), biggest first.
11. Top 10 customers by total paid spend: id, name, spend.
12. Customers with more than 20 orders. Explain WHERE vs HAVING with this query.
13. **T** `customers LEFT JOIN orders ... WHERE orders.status = 'paid'`: how many customers come back, and why is it not all of them? Rewrite so customers without paid orders are still listed.
14. **T** After `customers c LEFT JOIN orders o ON o.customer_id = c.id`, run `count(*)`, `count(DISTINCT c.id)`, `count(o.id)`. Explain the three numbers.
15. Paid revenue per month in 2026, in month order.
16. **T** `SELECT sum(o.total) FROM orders o JOIN order_items i ON i.order_id = o.id`: why is it too big? Give the correct figure two ways.

## C. CTEs and window functions (SQ4, SQ5)
17. Customers whose paid spend is above the average paid spend per customer (use a CTE). Top 20.
18. First 20 orders (by id) whose total is above that same customer's average order total (correlated subquery). Then say how a join/window version would differ.
19. Latest order per customer (first 20 customers). Break ties deterministically.
20. Top 3 products by revenue inside each category.
21. Daily paid revenue for November 2026 with a running total.
22. Average number of days between a customer's consecutive orders (LAG).
23. **T** For customers ranked by order count, show `row_number`, `rank`, `dense_rank` side by side for the top 30. Explain what differs at ties.
24. Each category's share of total revenue in percent (window over the whole result).

## D. Design, indexes, EXPLAIN (SQ6, SQ7, SQ8)
25. `EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE customer_id = 4242;` Paste the plan. Which scan, how many rows removed by filter, execution time?
26. Add the right index, `ANALYZE`, run Q25 again. Before/after table: scan type, buffers, time. Why was there no index already (we declared a foreign key)?
27. Query: paid orders since 2026-06-01, newest 50. Design one index for it. Explain your column order and why.
28. **T** With an index on `created_at`, `WHERE date_trunc('day', created_at) = '2026-06-01'` still scans the table. Prove it with EXPLAIN and rewrite it so the index is used.
29. **T** `email LIKE 'c42%'` vs `email LIKE '%@example.test'`: which can a plain B-tree help and which cannot? What would help the other?
30. Pagination: `ORDER BY created_at DESC, id DESC OFFSET 100000 LIMIT 20` vs keyset pagination for the same page. Compare timings and explain why OFFSET degrades.
31. Find a plan node where estimated rows and actual rows differ a lot. What does `ANALYZE` change?
32. Time inserting/updating a batch of 20k rows in `events` before and after adding three indexes. What does an index cost?
33. List three weaknesses of this schema (look at status, FKs, nullability, money, etc.). Fix one with a constraint and show an invalid insert failing.

## E. Transactions (SQ9) (two psql sessions open at once)
34. Reproduce a lost update: two sessions read a counter, both write it back. Fix it two ways (atomic UPDATE, SELECT ... FOR UPDATE).
35. Reproduce a deadlock between two sessions. Paste the error and say how to avoid it.
36. Show a non-repeatable read under READ COMMITTED and show it gone under REPEATABLE READ.
37. **T** After an error inside a transaction block, what state is the transaction in, and what does the next statement do? Show it.
