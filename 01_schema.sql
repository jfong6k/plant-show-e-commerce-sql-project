-- ============================================================
-- PLANT SHOP E-COMMERCE SQL PROJECT — SCHEMA (PostgreSQL)
-- ============================================================

DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

-- ------------------------------------------------------------
-- CUSTOMERS
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id      SERIAL PRIMARY KEY,
    first_name       VARCHAR(50)  NOT NULL,
    last_name        VARCHAR(50)  NOT NULL,
    email            VARCHAR(100) UNIQUE NOT NULL,
    city             VARCHAR(50),
    state            VARCHAR(50),
    country          VARCHAR(50),
    signup_date      DATE NOT NULL,
    customer_segment VARCHAR(20) DEFAULT 'standard'   -- standard, vip, wholesale (e.g. florists/offices)
);

-- ------------------------------------------------------------
-- CATEGORIES
-- Plant shop categories, with self-referencing subcategories
-- ------------------------------------------------------------
CREATE TABLE categories (
    category_id        SERIAL PRIMARY KEY,
    category_name       VARCHAR(50) NOT NULL,
    parent_category_id  INT REFERENCES categories(category_id)
);

-- ------------------------------------------------------------
-- PRODUCTS
-- Plants + hard goods (pots, soil, tools). Includes plant-specific
-- attributes: light needs, difficulty, pet safety.
-- ------------------------------------------------------------
CREATE TABLE products (
    product_id       SERIAL PRIMARY KEY,
    product_name     VARCHAR(100) NOT NULL,
    category_id      INT REFERENCES categories(category_id),
    unit_price       NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    unit_cost        NUMERIC(10,2) NOT NULL CHECK (unit_cost >= 0),
    stock_quantity   INT NOT NULL DEFAULT 0,
    light_requirement VARCHAR(20),   -- low, medium, bright_indirect, full_sun, n/a (for hard goods)
    difficulty_level  VARCHAR(20),   -- easy, moderate, difficult, n/a
    pet_safe          BOOLEAN,       -- NULL for hard goods
    is_active         BOOLEAN DEFAULT TRUE,
    created_at        DATE NOT NULL
);

-- ------------------------------------------------------------
-- ORDERS
-- ------------------------------------------------------------
CREATE TABLE orders (
    order_id         SERIAL PRIMARY KEY,
    customer_id      INT NOT NULL REFERENCES customers(customer_id),
    order_date       TIMESTAMP NOT NULL,
    order_status     VARCHAR(20) NOT NULL DEFAULT 'completed', -- completed, cancelled, returned, pending
    shipping_city    VARCHAR(50),
    shipping_country VARCHAR(50),
    discount_amount  NUMERIC(10,2) DEFAULT 0,
    season           VARCHAR(10)   -- spring, summer, fall, winter (derived at insert time for convenience)
);

-- ------------------------------------------------------------
-- ORDER ITEMS
-- ------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id   SERIAL PRIMARY KEY,
    order_id        INT NOT NULL REFERENCES orders(order_id),
    product_id      INT NOT NULL REFERENCES products(product_id),
    quantity        INT NOT NULL CHECK (quantity > 0),
    unit_price      NUMERIC(10,2) NOT NULL   -- price at time of purchase
);

-- ------------------------------------------------------------
-- PAYMENTS
-- ------------------------------------------------------------
CREATE TABLE payments (
    payment_id      SERIAL PRIMARY KEY,
    order_id        INT NOT NULL REFERENCES orders(order_id),
    payment_method  VARCHAR(20) NOT NULL,  -- credit_card, paypal, gift_card, bank_transfer
    payment_date    TIMESTAMP NOT NULL,
    amount          NUMERIC(10,2) NOT NULL
);

-- ------------------------------------------------------------
-- REVIEWS
-- Includes "plant_survived" — a nice domain-specific twist:
-- did the customer's plant live? (common concern for plant shops)
-- ------------------------------------------------------------
CREATE TABLE reviews (
    review_id       SERIAL PRIMARY KEY,
    product_id      INT NOT NULL REFERENCES products(product_id),
    customer_id     INT NOT NULL REFERENCES customers(customer_id),
    rating          INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    plant_survived  BOOLEAN,   -- NULL for hard-goods reviews
    review_date     DATE NOT NULL,
    review_text     VARCHAR(500)
);

-- ------------------------------------------------------------
-- Indexes
-- ------------------------------------------------------------
CREATE INDEX idx_orders_customer   ON orders(customer_id);
CREATE INDEX idx_orders_date       ON orders(order_date);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_prod  ON order_items(product_id);
CREATE INDEX idx_products_category ON products(category_id);
