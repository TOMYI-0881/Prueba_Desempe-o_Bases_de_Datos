-- =====================================================================
-- HOW TO RUN THIS FILE
-- 1) Create the database first (only once, outside this script):
--      psql -U postgres -c "CREATE DATABASE bd_thomas_garcia_esthercita;"
-- 2) Connect to it and run this file:
--      psql -U postgres -d bd_thomas_garcia_esthercita -f ecomarket_setup.sql
-- =====================================================================

-- =====================================================================
-- EcoMarket Riwi S.A.S. - DDL Script
-- Database: bd_thomas_garcia_esthercita
-- Normalization level: 3NF
-- Naming convention: English, prefix eco_
-- Style: explicit, traditional syntax (named CONSTRAINTs, no shorthand)
-- Creation order respects FK dependencies: parent tables before child
-- tables.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Drop tables if they exist (clean re-run), children first
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS eco_inventory;
DROP TABLE IF EXISTS eco_order_detail;
DROP TABLE IF EXISTS eco_order;
DROP TABLE IF EXISTS eco_product;
DROP TABLE IF EXISTS eco_category;
DROP TABLE IF EXISTS eco_distribution_center;
DROP TABLE IF EXISTS eco_customer;
DROP TABLE IF EXISTS eco_city;
DROP TABLE IF EXISTS eco_country;

-- Drop sequences (children first, same order as tables)
DROP SEQUENCE IF EXISTS eco_inventory_id_seq;
DROP SEQUENCE IF EXISTS eco_order_detail_id_seq;
DROP SEQUENCE IF EXISTS eco_order_id_seq;
DROP SEQUENCE IF EXISTS eco_distribution_center_id_seq;
DROP SEQUENCE IF EXISTS eco_product_id_seq;
DROP SEQUENCE IF EXISTS eco_category_id_seq;
DROP SEQUENCE IF EXISTS eco_customer_id_seq;
DROP SEQUENCE IF EXISTS eco_city_id_seq;
DROP SEQUENCE IF EXISTS eco_country_id_seq;

-- =====================================================================
-- 1. eco_country  (no dependencies)
-- =====================================================================
CREATE SEQUENCE eco_country_id_seq;

CREATE TABLE eco_country (
    id   INTEGER NOT NULL DEFAULT nextval('eco_country_id_seq'),
    name VARCHAR(100) NOT NULL,
    CONSTRAINT pk_country PRIMARY KEY (id),
    CONSTRAINT uq_country_name UNIQUE (name)
);

ALTER SEQUENCE eco_country_id_seq OWNED BY eco_country.id;

-- =====================================================================
-- 2. eco_city  (depends on eco_country)
-- =====================================================================
CREATE SEQUENCE eco_city_id_seq;

CREATE TABLE eco_city (
    id         INTEGER NOT NULL DEFAULT nextval('eco_city_id_seq'),
    name       VARCHAR(100) NOT NULL,
    id_country INTEGER NOT NULL,
    CONSTRAINT pk_city PRIMARY KEY (id),
    CONSTRAINT fk_city_country FOREIGN KEY (id_country)
        REFERENCES eco_country (id),
    CONSTRAINT uq_city_name_country UNIQUE (name, id_country)
);

ALTER SEQUENCE eco_city_id_seq OWNED BY eco_city.id;

-- =====================================================================
-- 3. eco_customer  (no dependencies)
-- =====================================================================
CREATE SEQUENCE eco_customer_id_seq;

CREATE TABLE eco_customer (
    id   INTEGER NOT NULL DEFAULT nextval('eco_customer_id_seq'),
    name VARCHAR(150) NOT NULL,
    CONSTRAINT pk_customer PRIMARY KEY (id),
    CONSTRAINT uq_customer_name UNIQUE (name)
);

ALTER SEQUENCE eco_customer_id_seq OWNED BY eco_customer.id;

-- =====================================================================
-- 4. eco_category  (no dependencies)
-- =====================================================================
CREATE SEQUENCE eco_category_id_seq;

CREATE TABLE eco_category (
    id   INTEGER NOT NULL DEFAULT nextval('eco_category_id_seq'),
    name VARCHAR(100) NOT NULL,
    CONSTRAINT pk_category PRIMARY KEY (id),
    CONSTRAINT uq_category_name UNIQUE (name)
);

ALTER SEQUENCE eco_category_id_seq OWNED BY eco_category.id;

-- =====================================================================
-- 5. eco_product  (depends on eco_category)
-- =====================================================================
CREATE SEQUENCE eco_product_id_seq;

CREATE TABLE eco_product (
    id          INTEGER NOT NULL DEFAULT nextval('eco_product_id_seq'),
    name        VARCHAR(150) NOT NULL,
    id_category INTEGER NOT NULL,
    CONSTRAINT pk_product PRIMARY KEY (id),
    CONSTRAINT fk_product_category FOREIGN KEY (id_category)
        REFERENCES eco_category (id),
    CONSTRAINT uq_product_name UNIQUE (name)
);

ALTER SEQUENCE eco_product_id_seq OWNED BY eco_product.id;

-- =====================================================================
-- 6. eco_distribution_center  (depends on eco_city)
-- =====================================================================
CREATE SEQUENCE eco_distribution_center_id_seq;

CREATE TABLE eco_distribution_center (
    id      INTEGER NOT NULL DEFAULT nextval('eco_distribution_center_id_seq'),
    name    VARCHAR(150) NOT NULL,
    id_city INTEGER NOT NULL,
    CONSTRAINT pk_distribution_center PRIMARY KEY (id),
    CONSTRAINT fk_distribution_center_city FOREIGN KEY (id_city)
        REFERENCES eco_city (id),
    CONSTRAINT uq_distribution_center_name UNIQUE (name)
);

ALTER SEQUENCE eco_distribution_center_id_seq OWNED BY eco_distribution_center.id;

-- =====================================================================
-- 7. eco_order  (depends on eco_customer, eco_city, eco_distribution_center)
--
-- Note: id_city is kept as an independent attribute of the order.
-- Verified against the source data that it does NOT always match the
-- city of id_distribution_center (e.g. order O1009 uses a distribution
-- center located in Barranquilla but has id_city = Cartagena), and it
-- is not functionally dependent on the customer either (the same
-- customer appears with different cities across different orders).
-- It represents the order's own destination/delivery city, so keeping
-- it here satisfies 3NF (no transitive dependency).
-- =====================================================================
CREATE SEQUENCE eco_order_id_seq;

CREATE TABLE eco_order (
    id                     INTEGER NOT NULL DEFAULT nextval('eco_order_id_seq'),
    order_code             VARCHAR(20) NOT NULL,
    id_customer            INTEGER NOT NULL,
    id_city                INTEGER NOT NULL,
    id_distribution_center INTEGER NOT NULL,
    order_date             DATE NOT NULL,
    CONSTRAINT pk_order PRIMARY KEY (id),
    CONSTRAINT fk_order_customer FOREIGN KEY (id_customer)
        REFERENCES eco_customer (id),
    CONSTRAINT fk_order_city FOREIGN KEY (id_city)
        REFERENCES eco_city (id),
    CONSTRAINT fk_order_distribution_center FOREIGN KEY (id_distribution_center)
        REFERENCES eco_distribution_center (id),
    CONSTRAINT uq_order_code UNIQUE (order_code)
);

ALTER SEQUENCE eco_order_id_seq OWNED BY eco_order.id;

-- =====================================================================
-- 8. eco_order_detail  (depends on eco_order, eco_product)
-- =====================================================================
CREATE SEQUENCE eco_order_detail_id_seq;

CREATE TABLE eco_order_detail (
    id         INTEGER NOT NULL DEFAULT nextval('eco_order_detail_id_seq'),
    id_order   INTEGER NOT NULL,
    id_product INTEGER NOT NULL,
    quantity   NUMERIC(10,2) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    CONSTRAINT pk_order_detail PRIMARY KEY (id),
    CONSTRAINT fk_order_detail_order FOREIGN KEY (id_order)
        REFERENCES eco_order (id) ON DELETE CASCADE,
    CONSTRAINT fk_order_detail_product FOREIGN KEY (id_product)
        REFERENCES eco_product (id),
    CONSTRAINT uq_order_detail_order_product UNIQUE (id_order, id_product),
    CONSTRAINT ck_order_detail_quantity CHECK (quantity > 0),
    CONSTRAINT ck_order_detail_unit_price CHECK (unit_price >= 0)
);

ALTER SEQUENCE eco_order_detail_id_seq OWNED BY eco_order_detail.id;

-- =====================================================================
-- 9. eco_inventory  (depends on eco_product, eco_distribution_center)
-- =====================================================================
CREATE SEQUENCE eco_inventory_id_seq;

CREATE TABLE eco_inventory (
    id                     INTEGER NOT NULL DEFAULT nextval('eco_inventory_id_seq'),
    id_product             INTEGER NOT NULL,
    id_distribution_center INTEGER NOT NULL,
    stock                  INTEGER NOT NULL,
    CONSTRAINT pk_inventory PRIMARY KEY (id),
    CONSTRAINT fk_inventory_product FOREIGN KEY (id_product)
        REFERENCES eco_product (id),
    CONSTRAINT fk_inventory_distribution_center FOREIGN KEY (id_distribution_center)
        REFERENCES eco_distribution_center (id),
    CONSTRAINT uq_inventory_product_center UNIQUE (id_product, id_distribution_center),
    CONSTRAINT ck_inventory_stock CHECK (stock >= 0)
);

ALTER SEQUENCE eco_inventory_id_seq OWNED BY eco_inventory.id;

-- =====================================================================
-- Indexes on foreign keys (primary keys are already indexed automatically)
-- =====================================================================
CREATE INDEX idx_city_country ON eco_city (id_country);
CREATE INDEX idx_product_category ON eco_product (id_category);
CREATE INDEX idx_distribution_center_city ON eco_distribution_center (id_city);
CREATE INDEX idx_order_customer ON eco_order (id_customer);
CREATE INDEX idx_order_city ON eco_order (id_city);
CREATE INDEX idx_order_distribution_center ON eco_order (id_distribution_center);
CREATE INDEX idx_order_detail_order ON eco_order_detail (id_order);
CREATE INDEX idx_order_detail_product ON eco_order_detail (id_product);
CREATE INDEX idx_inventory_product ON eco_inventory (id_product);
CREATE INDEX idx_inventory_distribution_center ON eco_inventory (id_distribution_center);
-- =====================================================================
-- EcoMarket Riwi S.A.S. - Data Load Script
-- Loaded via INSERT statements built from the source Excel file
-- Note: decimal prices converted from comma to dot notation
-- (e.g. 2,5 -> 2.5) since PostgreSQL NUMERIC requires dot decimals.
-- =====================================================================

-- eco_country
INSERT INTO eco_country (id, name) VALUES
(1, 'Colombia');

-- eco_city
INSERT INTO eco_city (id, name, id_country) VALUES
(1, 'Bogota', 1),
(2, 'Medellin', 1),
(3, 'Cali', 1),
(4, 'Barranquilla', 1),
(5, 'Cartagena', 1),
(6, 'Bucaramanga', 1),
(7, 'Pereira', 1),
(8, 'Manizales', 1),
(9, 'Cucuta', 1);

-- eco_customer
INSERT INTO eco_customer (id, name) VALUES
(1, 'EcoStore'),
(2, 'FoodPlus'),
(3, 'FreshMart'),
(4, 'GreenBuy'),
(5, 'MarketOne'),
(6, 'MiniShop'),
(7, 'QuickFood'),
(8, 'RetailCo'),
(9, 'SuperMax');

-- eco_category
INSERT INTO eco_category (id, name) VALUES
(1, 'Dairy'),
(2, 'Fruits'),
(3, 'Grains'),
(4, 'Meat'),
(5, 'Oils'),
(6, 'Vegetables');

-- eco_product
INSERT INTO eco_product (id, name, id_category) VALUES
(1, 'Apple Gala', 2),
(2, 'Banana', 2),
(3, 'Whole Milk', 1),
(4, 'Chicken Breast', 4),
(5, 'Rice 1kg', 3),
(6, 'Olive Oil', 5),
(7, 'Eggs x12', 1),
(8, 'Tomato', 6),
(9, 'Lettuce', 6),
(10, 'Pasta', 3);

-- eco_distribution_center
-- id_city taken from source: 1->1, 2->2, 3->3, 4->4, 5->6, 6->7
INSERT INTO eco_distribution_center (id, name, id_city) VALUES
(1, 'North Center', 1),
(2, 'West Center', 2),
(3, 'South Hub', 3),
(4, 'Coastal DC', 4),
(5, 'East Hub', 6),
(6, 'Coffee DC', 7);

-- eco_order
-- id_city kept as an independent attribute of the order (see DDL comment)
INSERT INTO eco_order (id, order_code, id_customer, id_city, id_distribution_center, order_date) VALUES
(1, 'O1001', 9, 1, 1, '2026-05-01'),
(2, 'O1002', 9, 1, 1, '2026-05-02'),
(3, 'O1003', 3, 2, 2, '2026-05-02'),
(4, 'O1004', 3, 2, 2, '2026-05-03'),
(5, 'O1005', 6, 3, 3, '2026-05-04'),
(6, 'O1006', 6, 3, 3, '2026-05-05'),
(7, 'O1007', 9, 4, 4, '2026-05-06'),
(8, 'O1008', 9, 4, 4, '2026-05-07'),
(9, 'O1009', 1, 5, 4, '2026-05-08'),
(10, 'O1010', 1, 5, 4, '2026-05-09'),
(11, 'O1011', 5, 6, 5, '2026-05-10'),
(12, 'O1012', 5, 6, 5, '2026-05-11'),
(13, 'O1013', 8, 7, 6, '2026-05-12'),
(14, 'O1014', 8, 7, 6, '2026-05-13'),
(15, 'O1015', 2, 8, 6, '2026-05-14'),
(16, 'O1016', 2, 8, 6, '2026-05-15'),
(17, 'O1017', 4, 1, 1, '2026-05-16'),
(18, 'O1018', 4, 1, 1, '2026-05-17'),
(19, 'O1019', 7, 9, 5, '2026-05-18'),
(20, 'O1020', 7, 9, 5, '2026-05-19');

-- eco_order_detail
INSERT INTO eco_order_detail (id, id_order, id_product, quantity, unit_price) VALUES
(1, 1, 1, 10, 2.5),
(2, 2, 1, 5, 2.5),
(3, 3, 2, 20, 1.2),
(4, 4, 2, 15, 1.2),
(5, 5, 3, 12, 3.8),
(6, 6, 3, 8, 3.8),
(7, 7, 4, 25, 6.5),
(8, 8, 4, 10, 6.5),
(9, 9, 5, 30, 2.0),
(10, 10, 5, 18, 2.0),
(11, 11, 6, 6, 8.9),
(12, 12, 6, 4, 8.9),
(13, 13, 7, 14, 4.2),
(14, 14, 7, 9, 4.2),
(15, 15, 8, 22, 1.8),
(16, 16, 8, 16, 1.8),
(17, 17, 9, 11, 1.1),
(18, 18, 9, 7, 1.1),
(19, 19, 10, 19, 2.3),
(20, 20, 10, 13, 2.3);

-- eco_inventory
INSERT INTO eco_inventory (id, id_product, id_distribution_center, stock) VALUES
(1, 1, 1, 95),
(2, 2, 2, 165),
(3, 3, 3, 52),
(4, 4, 4, 60),
(5, 5, 4, 182),
(6, 6, 5, 36),
(7, 7, 6, 81),
(8, 8, 6, 104),
(9, 9, 1, 43),
(10, 10, 5, 127);

-- Reset sequences after manual ID inserts
SELECT setval('eco_country_id_seq', (SELECT MAX(id) FROM eco_country));
SELECT setval('eco_city_id_seq', (SELECT MAX(id) FROM eco_city));
SELECT setval('eco_customer_id_seq', (SELECT MAX(id) FROM eco_customer));
SELECT setval('eco_category_id_seq', (SELECT MAX(id) FROM eco_category));
SELECT setval('eco_product_id_seq', (SELECT MAX(id) FROM eco_product));
SELECT setval('eco_distribution_center_id_seq', (SELECT MAX(id) FROM eco_distribution_center));
SELECT setval('eco_order_id_seq', (SELECT MAX(id) FROM eco_order));
SELECT setval('eco_order_detail_id_seq', (SELECT MAX(id) FROM eco_order_detail));
SELECT setval('eco_inventory_id_seq', (SELECT MAX(id) FROM eco_inventory));
