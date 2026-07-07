-- =====================================================================
-- EcoMarket Riwi S.A.S. - Business Queries
-- =====================================================================

-- ---------------------------------------------------------------------
-- Query 1: Available inventory per product
-- Need: as head of procurement, I need to know current stock to plan
-- new purchases.
-- ---------------------------------------------------------------------
SELECT
    p.id           AS product_id,
    p.name         AS product_name,
    c.name         AS category,
    SUM(i.stock)   AS total_stock
FROM eco_product p
JOIN eco_category c ON c.id = p.id_category
LEFT JOIN eco_inventory i ON i.id_product = p.id
GROUP BY p.id, p.name, c.name
ORDER BY total_stock DESC NULLS LAST;

-- ---------------------------------------------------------------------
-- Query 2: Order history by city
-- Need: as commercial director, I need to know which cities generate
-- the highest order volume.
-- ---------------------------------------------------------------------
SELECT
    city.name       AS city,
    COUNT(o.id)     AS total_orders
FROM eco_city city
JOIN eco_order o ON o.id_city = city.id
GROUP BY city.name
ORDER BY total_orders DESC;

-- ---------------------------------------------------------------------
-- Query 3: Total sold per category
-- Need: as CFO, I need to identify which categories generate the
-- highest revenue.
-- ---------------------------------------------------------------------
SELECT
    cat.name                                   AS category,
    SUM(od.quantity * od.unit_price)           AS total_revenue
FROM eco_category cat
JOIN eco_product p ON p.id_category = cat.id
JOIN eco_order_detail od ON od.id_product = p.id
GROUP BY cat.name
ORDER BY total_revenue DESC;

-- ---------------------------------------------------------------------
-- Query 4: Products with lowest inventory
-- Need: as logistics coordinator, I need to know which products are
-- about to run out.
-- ---------------------------------------------------------------------
SELECT
    p.name          AS product_name,
    dc.name         AS distribution_center,
    i.stock
FROM eco_inventory i
JOIN eco_product p ON p.id = i.id_product
JOIN eco_distribution_center dc ON dc.id = i.id_distribution_center
ORDER BY i.stock ASC
LIMIT 5;

-- ---------------------------------------------------------------------
-- Query 5: Customers with the highest number of orders
-- Need: as commercial director, I need to identify the most active
-- customers.
-- ---------------------------------------------------------------------
SELECT
    cust.name       AS customer,
    COUNT(o.id)     AS total_orders
FROM eco_customer cust
JOIN eco_order o ON o.id_customer = cust.id
GROUP BY cust.name
ORDER BY total_orders DESC;

-- ---------------------------------------------------------------------
-- Query 6: Economic value of inventory per distribution center
-- Need: as general manager, I need to know the value of the inventory
-- stored in each logistics center. Value is estimated using the
-- average unit price observed for each product in order details.
-- ---------------------------------------------------------------------
SELECT
    dc.name                                            AS distribution_center,
    SUM(i.stock * price.avg_unit_price)                AS inventory_value
FROM eco_inventory i
JOIN eco_distribution_center dc ON dc.id = i.id_distribution_center
JOIN (
    SELECT id_product, AVG(unit_price) AS avg_unit_price
    FROM eco_order_detail
    GROUP BY id_product
) price ON price.id_product = i.id_product
GROUP BY dc.name
ORDER BY inventory_value DESC;
