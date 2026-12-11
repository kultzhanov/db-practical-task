-- Индекс создаётся на время эксперимента. ROLLBACK возвращает исходную схему.
BEGIN;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, placed_at
FROM orders
WHERE customer_id = 1
  AND placed_at >= timestamp '2025-11-01'
  AND placed_at < timestamp '2025-11-02'
ORDER BY placed_at;

CREATE INDEX orders_customer_placed_idx ON orders (customer_id, placed_at);

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, placed_at
FROM orders
WHERE customer_id = 1
  AND placed_at >= timestamp '2025-11-01'
  AND placed_at < timestamp '2025-11-02'
ORDER BY placed_at;

ROLLBACK;
