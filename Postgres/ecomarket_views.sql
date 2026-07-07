-- =====================================================================
-- EcoMarket Riwi S.A.S. - Extra: Commercial Analysis Views
-- =====================================================================

-- ---------------------------------------------------------------------
-- View 1: vw_sales_by_customer
-- Commercial view: total orders and total revenue per customer, with
-- their most recent order date. Useful for account management and
-- identifying top customers at a glance.
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS vw_sales_by_customer;

CREATE VIEW vw_sales_by_customer AS
SELECT
    c.id                            AS customer_id,
    c.name                          AS customer_name,
    COUNT(DISTINCT o.id)            AS total_orders,
    SUM(od.quantity * od.unit_price) AS total_revenue,
    MAX(o.order_date)               AS last_order_date
FROM eco_customer c
JOIN eco_order o        ON o.id_customer = c.id
JOIN eco_order_detail od ON od.id_order = o.id
GROUP BY c.id, c.name;

-- ---------------------------------------------------------------------
-- View 2: vw_sales_by_category_city
-- Commercial view: revenue generated per product category broken down
-- by destination city. Useful for regional commercial strategy and
-- identifying which categories perform best in each market.
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS vw_sales_by_category_city;

CREATE VIEW vw_sales_by_category_city AS
SELECT
    city.name                       AS city,
    cat.name                        AS category,
    SUM(od.quantity * od.unit_price) AS total_revenue,
    COUNT(DISTINCT o.id)            AS total_orders
FROM eco_order o
JOIN eco_city city         ON city.id = o.id_city
JOIN eco_order_detail od   ON od.id_order = o.id
JOIN eco_product p         ON p.id = od.id_product
JOIN eco_category cat      ON cat.id = p.id_category
GROUP BY city.name, cat.name;
