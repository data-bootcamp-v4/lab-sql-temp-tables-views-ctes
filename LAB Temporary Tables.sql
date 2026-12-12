USE Sakila;

-- Step 1: Create a View for Rental Information
-- =========================================================================
CREATE OR REPLACE VIEW customer_rental_summary AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(r.rental_id) AS rental_count
FROM customer c
LEFT JOIN rental r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email;



-- Step 2: Create a Temporary Table for Payment Details
-- =========================================================================
-- Drop the temporary table if it already exists from a previous run
DROP TEMPORARY TABLE IF EXISTS temp_customer_payment_summary;     

CREATE TEMPORARY TABLE temp_customer_payment_summary AS
SELECT 
    crs.customer_id,
    SUM(p.amount) AS total_paid
FROM customer_rental_summary crs
INNER JOIN payment p ON crs.customer_id = p.customer_id
GROUP BY crs.customer_id;


-- Step 3: Create a CTE and the Final Customer Summary Report
-- =========================================================================
WITH cte_customer_summary AS (
    SELECT 
        crs.customer_name,
        crs.email,
        crs.rental_count,
        tps.total_paid
    FROM customer_rental_summary crs
    INNER JOIN temp_customer_payment_summary tps 
        ON crs.customer_id = tps.customer_id
)
SELECT 
    customer_name,
    email,
    rental_count,
    total_paid,
    -- Derived column calculating average payment per rental
    -- ROUND is applied to clean up decimal currency values
    ROUND((total_paid / rental_count), 2) AS average_payment_per_rental
FROM cte_customer_summary
ORDER BY total_paid DESC; -- Optional sorting to show top spending customers first
