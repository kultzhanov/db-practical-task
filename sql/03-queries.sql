-- Сумма платежей по заказам. Заказы без оплаты остаются в отчёте.
WITH payment_totals AS (
    SELECT order_id, SUM(amount) AS paid_amount
    FROM payments
    GROUP BY order_id
)
SELECT o.order_id, c.full_name, s.label AS order_status,
    COALESCE(p.paid_amount, 0) AS paid_amount
FROM orders AS o
INNER JOIN customers AS c USING (customer_id)
INNER JOIN order_statuses AS s USING (status_code)
LEFT JOIN payment_totals AS p USING (order_id)
WHERE o.order_id BETWEEN 1 AND 12
ORDER BY o.order_id;

-- Порядковый номер оплаты и накопленная сумма по каждому клиенту.
SELECT o.customer_id, p.payment_id, p.paid_at, p.amount,
    ROW_NUMBER() OVER customer_payments AS payment_number,
    SUM(p.amount) OVER (
        customer_payments ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM payments AS p
JOIN orders AS o USING (order_id)
WHERE p.paid_at < timestamp '2025-01-01 02:00'
WINDOW customer_payments AS (PARTITION BY o.customer_id ORDER BY p.paid_at, p.payment_id)
ORDER BY o.customer_id, p.paid_at, p.payment_id;
