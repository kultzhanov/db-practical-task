BEGIN;

INSERT INTO customers VALUES (1, 'anna@example.test', 'Анна Орлова'),
    (2, 'pavel@example.test', 'Павел Серов'), (3, 'vera@example.test', 'Вера Ким');

INSERT INTO categories VALUES (1, 'Периферия'), (2, 'Накопители');

INSERT INTO products VALUES (1, 1, 'KB-01', 'Клавиатура', 1500),
    (2, 1, 'MS-02', 'Мышь', 850), (3, 2, 'SD-03', 'SSD', 4200);

INSERT INTO order_statuses VALUES ('paid', 'Оплачен'), ('open', 'Открыт'),
    ('cancelled', 'Отменён');

INSERT INTO payment_methods VALUES ('card', 'Карта'), ('sbp', 'СБП');

INSERT INTO orders
SELECT id, 1 + (id - 1) % 2,
    CASE WHEN id % 10 = 0 THEN 'cancelled' WHEN id % 4 = 0 THEN 'open' ELSE 'paid' END,
    timestamp '2025-01-01' + (id - 1) * interval '10 minutes'
FROM generate_series(1, 100000) AS ids(id);

INSERT INTO order_items
SELECT order_id, 1, product_id, 1 + order_id % 3, list_price
FROM orders
JOIN products ON product_id = 1 + order_id % 3
UNION ALL
SELECT order_id, 2, 1, 1, 1400 FROM orders WHERE order_id % 5 = 0;

INSERT INTO payments
SELECT order_id, order_id, 'card', placed_at + interval '15 minutes',
    SUM(quantity * unit_price)
FROM orders JOIN order_items USING (order_id)
WHERE status_code = 'paid'
GROUP BY order_id, placed_at;

-- Один оплаченный заказ с двумя платежами для проверки агрегации.
UPDATE payments SET amount = amount - 100 WHERE payment_id = 1;
INSERT INTO payments VALUES (100001, 1, 'sbp', '2025-01-01 00:20', 100);

COMMIT;
ANALYZE;
