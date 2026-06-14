-- =============================================
-- Schema Setup : SalesDB
-- Author       : Aeshita Kesarwani
-- Description  : Creates all tables required to run
--                the stored procedures in this portfolio.
--                Run this before seed_data.sql.
-- =============================================

-- (For SQL Server)
-- CREATE DATABASE SalesDB;
-- USE SalesDB;
-- GO

-- ─────────────────────────────────────────────
-- CUSTOMERS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS customers (
    customer_id     INT           PRIMARY KEY,
    customer_name   VARCHAR(120)  NOT NULL,
    email           VARCHAR(200),
    city            VARCHAR(80),
    region          VARCHAR(50),
    segment         VARCHAR(50),          -- e.g. Retail, Corporate, SME
    created_date    DATE          DEFAULT CURRENT_DATE
);

-- ─────────────────────────────────────────────
-- EMPLOYEES (Sales Reps)
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS employees (
    employee_id     INT           PRIMARY KEY,
    employee_name   VARCHAR(120)  NOT NULL,
    region          VARCHAR(50),
    manager_id      INT,
    hire_date       DATE
);

-- ─────────────────────────────────────────────
-- SUPPLIERS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id     INT           PRIMARY KEY,
    supplier_name   VARCHAR(120)  NOT NULL,
    country         VARCHAR(80),
    lead_time_days  INT
);

-- ─────────────────────────────────────────────
-- PRODUCTS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
    product_id       INT            PRIMARY KEY,
    product_name     VARCHAR(200)   NOT NULL,
    category         VARCHAR(80),
    supplier_id      INT            REFERENCES suppliers(supplier_id),
    unit_cost        DECIMAL(10,2),
    reorder_point    INT            DEFAULT 20,
    reorder_quantity INT            DEFAULT 100
);

-- ─────────────────────────────────────────────
-- INVENTORY
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS inventory (
    product_id       INT  PRIMARY KEY REFERENCES products(product_id),
    quantity_on_hand INT  NOT NULL DEFAULT 0,
    last_updated     DATE DEFAULT CURRENT_DATE
);

-- ─────────────────────────────────────────────
-- ORDERS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
    order_id      INT           PRIMARY KEY,
    customer_id   INT           REFERENCES customers(customer_id),
    employee_id   INT           REFERENCES employees(employee_id),
    order_date    DATE          NOT NULL,
    ship_date     DATE,
    status        VARCHAR(30)   DEFAULT 'Completed'  -- Completed, Cancelled, Pending
);

-- ─────────────────────────────────────────────
-- ORDER ITEMS
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS order_items (
    order_item_id  INT            PRIMARY KEY,
    order_id       INT            REFERENCES orders(order_id),
    product_id     INT            REFERENCES products(product_id),
    quantity       INT            NOT NULL,
    unit_price     DECIMAL(10,2)  NOT NULL,
    discount_pct   DECIMAL(5,2)   DEFAULT 0
);

-- ─────────────────────────────────────────────
-- INDEXES (performance)
-- ─────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_orders_date        ON orders(order_date);
CREATE INDEX IF NOT EXISTS idx_orders_customer    ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_employee    ON orders(employee_id);
CREATE INDEX IF NOT EXISTS idx_order_items_order  ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_prod   ON order_items(product_id);
