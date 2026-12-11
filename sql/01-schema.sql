BEGIN;

CREATE TABLE customers (
    customer_id integer PRIMARY KEY,
    email text NOT NULL UNIQUE,
    full_name text NOT NULL
);

CREATE TABLE categories (
    category_id integer PRIMARY KEY,
    name text NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id integer PRIMARY KEY,
    category_id integer NOT NULL REFERENCES categories,
    sku text NOT NULL UNIQUE,
    name text NOT NULL,
    list_price numeric(12,2) NOT NULL CHECK (list_price > 0)
);

CREATE TABLE order_statuses (
    status_code text PRIMARY KEY,
    label text NOT NULL UNIQUE
);

CREATE TABLE orders (
    order_id integer PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customers,
    status_code text NOT NULL REFERENCES order_statuses,
    placed_at timestamp NOT NULL
);

CREATE TABLE order_items (
    order_id integer NOT NULL REFERENCES orders,
    line_no integer NOT NULL CHECK (line_no > 0),
    product_id integer NOT NULL REFERENCES products,
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(12,2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, line_no)
);

CREATE TABLE payment_methods (
    method_code text PRIMARY KEY,
    label text NOT NULL UNIQUE
);

CREATE TABLE payments (
    payment_id integer PRIMARY KEY,
    order_id integer NOT NULL REFERENCES orders,
    method_code text NOT NULL REFERENCES payment_methods,
    paid_at timestamp NOT NULL,
    amount numeric(12,2) NOT NULL CHECK (amount > 0)
);

COMMIT;
