-- =====================================================================
-- EcoMarket Riwi S.A.S. - Extra: Stored Procedure
-- fn_get_customer(p_customer_id):
--   - If a customer ID is provided, returns that single customer.
--   - If NULL is provided, returns all customers.
--
-- Implementation note: PostgreSQL's CREATE PROCEDURE cannot return a
-- result set directly (it only supports OUT/INOUT parameters or
-- side-effect operations, called with CALL). Since the business need
-- here is "return rows for a query", a set-returning FUNCTION is the
-- correct and idiomatic PostgreSQL tool to fulfil the requirement: it
-- can be queried directly with a plain SELECT, just like a stored
-- procedure that returns a result set in other database engines.
-- =====================================================================

DROP FUNCTION IF EXISTS fn_get_customer(INTEGER);

CREATE OR REPLACE FUNCTION fn_get_customer(p_customer_id INTEGER)
RETURNS TABLE (id INTEGER, name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_customer_id IS NULL THEN
        -- No ID given: return every customer
        RETURN QUERY
        SELECT c.id, c.name FROM eco_customer c ORDER BY c.id;
    ELSE
        -- Specific ID given: return only that customer
        RETURN QUERY
        SELECT c.id, c.name FROM eco_customer c WHERE c.id = p_customer_id;
    END IF;
END;
$$;

-- ---------------------------------------------------------------------
-- Usage examples:
--
-- 1) Get a single customer by ID:
--      SELECT * FROM fn_get_customer(3);
--
-- 2) Get all customers (pass NULL):
--      SELECT * FROM fn_get_customer(NULL);
-- ---------------------------------------------------------------------
