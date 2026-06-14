-- =============================================
-- Seed Data : SalesDB
-- Author    : Aeshita Kesarwani
-- Description : Inserts realistic sample data to test all
--               stored procedures. Run after create_tables.sql.
-- =============================================

-- ─────────────────────────────────────────────
-- SUPPLIERS
-- ─────────────────────────────────────────────
INSERT INTO suppliers VALUES (1, 'Reliance Suppliers', 'India', 5);
INSERT INTO suppliers VALUES (2, 'TechParts Co.', 'China', 14);
INSERT INTO suppliers VALUES (3, 'GlobalGoods Ltd.', 'Germany', 10);

-- ─────────────────────────────────────────────
-- PRODUCTS
-- ─────────────────────────────────────────────
INSERT INTO products VALUES (101, 'Wireless Keyboard', 'Electronics',   1, 450.00,  15, 80);
INSERT INTO products VALUES (102, 'USB Hub 7-Port',    'Electronics',   2, 320.00,  20, 100);
INSERT INTO products VALUES (103, 'Office Chair',      'Furniture',     3, 3200.00, 5,  20);
INSERT INTO products VALUES (104, 'Notebook A5',       'Stationery',    1, 45.00,   50, 200);
INSERT INTO products VALUES (105, 'Webcam HD',         'Electronics',   2, 980.00,  10, 50);
INSERT INTO products VALUES (106, 'Desk Lamp LED',     'Furniture',     3, 550.00,  12, 60);
INSERT INTO products VALUES (107, 'Mechanical Pen',    'Stationery',    1, 85.00,   30, 150);
INSERT INTO products VALUES (108, 'Monitor 24"',       'Electronics',   2, 8500.00, 8,  25);

-- ─────────────────────────────────────────────
-- INVENTORY
-- ─────────────────────────────────────────────
INSERT INTO inventory VALUES (101, 40,  CURRENT_DATE);
INSERT INTO inventory VALUES (102, 18,  CURRENT_DATE);   -- Below reorder point
INSERT INTO inventory VALUES (103, 3,   CURRENT_DATE);   -- Critical
INSERT INTO inventory VALUES (104, 220, CURRENT_DATE);
INSERT INTO inventory VALUES (105, 0,   CURRENT_DATE);   -- Out of stock
INSERT INTO inventory VALUES (106, 25,  CURRENT_DATE);
INSERT INTO inventory VALUES (107, 90,  CURRENT_DATE);
INSERT INTO inventory VALUES (108, 6,   CURRENT_DATE);   -- Low stock

-- ─────────────────────────────────────────────
-- EMPLOYEES
-- ─────────────────────────────────────────────
INSERT INTO employees VALUES (1, 'Priya Sharma',  'North', NULL, '2022-03-01');
INSERT INTO employees VALUES (2, 'Rahul Verma',   'South', NULL, '2021-07-15');
INSERT INTO employees VALUES (3, 'Anjali Singh',  'East',  NULL, '2023-01-10');
INSERT INTO employees VALUES (4, 'Vikram Nair',   'West',  NULL, '2022-09-20');

-- ─────────────────────────────────────────────
-- CUSTOMERS
-- ─────────────────────────────────────────────
INSERT INTO customers VALUES (1001, 'Aditya Enterprises',  'aditya@ex.com',   'Delhi',     'North', 'Corporate',   '2022-01-15');
INSERT INTO customers VALUES (1002, 'Meera Retail Co.',    'meera@ex.com',    'Mumbai',    'West',  'Retail',      '2022-03-10');
INSERT INTO customers VALUES (1003, 'Sanjay Tech Hub',     'sanjay@ex.com',   'Bangalore', 'South', 'SME',         '2023-02-01');
INSERT INTO customers VALUES (1004, 'Patel Traders',       'patel@ex.com',    'Ahmedabad', 'West',  'Retail',      '2023-05-18');
INSERT INTO customers VALUES (1005, 'Rao Distributors',    'rao@ex.com',      'Hyderabad', 'South', 'Corporate',   '2022-11-30');
INSERT INTO customers VALUES (1006, 'Sharma Solutions',    'sharma@ex.com',   'Pune',      'West',  'SME',         '2024-01-05');
INSERT INTO customers VALUES (1007, 'Kumar Industries',    'kumar@ex.com',    'Chennai',   'South', 'Corporate',   '2023-08-22');
INSERT INTO customers VALUES (1008, 'Nair Supplies',       'nair@ex.com',     'Kochi',     'South', 'Retail',      '2024-03-14');

-- ─────────────────────────────────────────────
-- ORDERS  (2023 + 2024 for YoY comparison)
-- ─────────────────────────────────────────────
-- 2023 orders
INSERT INTO orders VALUES (501, 1001, 1, '2023-01-10', '2023-01-14', 'Completed');
INSERT INTO orders VALUES (502, 1002, 2, '2023-02-15', '2023-02-18', 'Completed');
INSERT INTO orders VALUES (503, 1003, 3, '2023-03-20', '2023-03-24', 'Completed');
INSERT INTO orders VALUES (504, 1004, 4, '2023-04-05', '2023-04-08', 'Completed');
INSERT INTO orders VALUES (505, 1005, 2, '2023-06-12', '2023-06-15', 'Completed');
INSERT INTO orders VALUES (506, 1001, 1, '2023-08-25', '2023-08-28', 'Completed');
INSERT INTO orders VALUES (507, 1002, 2, '2023-10-10', '2023-10-13', 'Cancelled');
INSERT INTO orders VALUES (508, 1003, 3, '2023-11-20', '2023-11-23', 'Completed');
INSERT INTO orders VALUES (509, 1006, 4, '2023-12-01', '2023-12-04', 'Completed');

-- 2024 orders
INSERT INTO orders VALUES (601, 1001, 1, '2024-01-08', '2024-01-11', 'Completed');
INSERT INTO orders VALUES (602, 1002, 2, '2024-02-14', '2024-02-17', 'Completed');
INSERT INTO orders VALUES (603, 1003, 3, '2024-03-18', '2024-03-21', 'Completed');
INSERT INTO orders VALUES (604, 1005, 1, '2024-04-22', '2024-04-25', 'Completed');
INSERT INTO orders VALUES (605, 1006, 4, '2024-05-30', '2024-06-02', 'Completed');
INSERT INTO orders VALUES (606, 1007, 2, '2024-06-15', '2024-06-18', 'Completed');
INSERT INTO orders VALUES (607, 1004, 3, '2024-07-10', '2024-07-13', 'Completed');
INSERT INTO orders VALUES (608, 1008, 4, '2024-08-05', '2024-08-08', 'Completed');
INSERT INTO orders VALUES (609, 1001, 1, '2024-09-20', '2024-09-23', 'Completed');
INSERT INTO orders VALUES (610, 1002, 2, '2024-10-15', '2024-10-18', 'Cancelled');
INSERT INTO orders VALUES (611, 1003, 3, '2024-11-28', '2024-12-01', 'Completed');
INSERT INTO orders VALUES (612, 1007, 1, '2024-12-10', '2024-12-13', 'Completed');

-- ─────────────────────────────────────────────
-- ORDER ITEMS
-- ─────────────────────────────────────────────
-- 2023
INSERT INTO order_items VALUES (5001, 501, 101, 5, 500.00, 5.0);
INSERT INTO order_items VALUES (5002, 501, 104, 20, 50.00, 0.0);
INSERT INTO order_items VALUES (5003, 502, 102, 3, 350.00, 0.0);
INSERT INTO order_items VALUES (5004, 503, 103, 2, 3500.00, 10.0);
INSERT INTO order_items VALUES (5005, 504, 106, 4, 600.00, 0.0);
INSERT INTO order_items VALUES (5006, 505, 108, 1, 9000.00, 5.0);
INSERT INTO order_items VALUES (5007, 506, 101, 10, 500.00, 8.0);
INSERT INTO order_items VALUES (5008, 508, 105, 2, 1000.00, 0.0);
INSERT INTO order_items VALUES (5009, 509, 107, 15, 90.00, 0.0);

-- 2024
INSERT INTO order_items VALUES (6001, 601, 101, 8,  520.00, 5.0);
INSERT INTO order_items VALUES (6002, 601, 108, 1, 9200.00, 3.0);
INSERT INTO order_items VALUES (6003, 602, 102, 5,  360.00, 0.0);
INSERT INTO order_items VALUES (6004, 603, 103, 3, 3800.00, 10.0);
INSERT INTO order_items VALUES (6005, 604, 106, 6,  620.00, 5.0);
INSERT INTO order_items VALUES (6006, 605, 104, 50,  52.00, 0.0);
INSERT INTO order_items VALUES (6007, 606, 105, 3, 1050.00, 0.0);
INSERT INTO order_items VALUES (6008, 607, 107, 20,  92.00, 0.0);
INSERT INTO order_items VALUES (6009, 608, 101, 4,  520.00, 0.0);
INSERT INTO order_items VALUES (6010, 609, 108, 2, 9200.00, 5.0);
INSERT INTO order_items VALUES (6011, 611, 103, 1, 3800.00, 0.0);
INSERT INTO order_items VALUES (6012, 612, 106, 8,  620.00, 8.0);
