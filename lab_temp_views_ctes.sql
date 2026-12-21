-- =====================================================
-- LAB | Temporary Tables, Views and CTEs (Sakila)
-- Creating a Customer Summary Report
-- Author: Ali Gasanov
-- =====================================================

USE sakila;

-- =====================================================
-- Step 1: Create a View
-- Rental summary for each customer:
-- customer ID, name, email address and total number of rentals (rental_count)
-- =====================================================
CREATE OR REPLACE VIEW customer_rental_summary AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(r.rental_id) AS rental_count
FROM customer AS c
JOIN rental AS r
    ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email;

-- Check the view
SELECT *
FROM customer_rental_summary
LIMIT 10;


-- =====================================================
-- Step 2: Create a Temporary Table
-- Total amount paid by each customer (total_paid),
-- using the rental summary view joined with the payment table
-- =====================================================
DROP TEMPORARY TABLE IF EXISTS customer_payment_summary;

CREATE TEMPORARY TABLE customer_payment_summary AS
SELECT
    crs.customer_id,
    SUM(p.amount) AS total_paid
FROM customer_rental_summary AS crs
JOIN payment AS p
    ON crs.customer_id = p.customer_id
GROUP BY crs.customer_id;

-- Check the temporary table
SELECT *
FROM customer_payment_summary
LIMIT 10;


-- =====================================================
-- Step 3: Create a CTE and the Customer Summary Report
-- The CTE joins the rental summary view with the payment summary
-- temporary table. The final report adds average_payment_per_rental,
-- derived from total_paid and rental_count.
-- =====================================================
WITH customer_summary AS (
    SELECT
        crs.customer_name,
        crs.email,
        crs.rental_count,
        cps.total_paid
    FROM customer_rental_summary AS crs
    JOIN customer_payment_summary AS cps
        ON crs.customer_id = cps.customer_id
)
SELECT
    customer_name,
    email,
    rental_count,
    total_paid,
    ROUND(total_paid / rental_count, 2) AS average_payment_per_rental
FROM customer_summary
ORDER BY total_paid DESC;