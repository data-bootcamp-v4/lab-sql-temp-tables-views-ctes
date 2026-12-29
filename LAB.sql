USE sakila;
SELECT * FROM customer LIMIT 5;
SELECT * FROM rental LIMIT 5;

-- Step 1: View with the rental summary per customer
CREATE OR REPLACE VIEW customer_rental_summary AS
SELECT c.customer_id, c.first_name, c.last_name, c.email, COUNT(r.rental_id) AS rental_count
FROM customer AS c
LEFT JOIN rental AS r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email;

-- Check the view
SELECT * FROM customer_rental_summary LIMIT 5;

-- Step 2: Temporary table with the total paid per customer
DROP TEMPORARY TABLE IF EXISTS customer_payment_summary;
CREATE TEMPORARY TABLE customer_payment_summary AS
SELECT crs.customer_id, COALESCE(SUM(p.amount), 0) AS total_paid
FROM customer_rental_summary AS crs
LEFT JOIN payment AS p ON crs.customer_id = p.customer_id
GROUP BY crs.customer_id;

-- Check the temporary table
SELECT * FROM customer_payment_summary LIMIT 5;

-- Step 3: CTE and customer summary report
WITH customer_summary AS (
    SELECT crs.first_name, crs.last_name, crs.email, crs.rental_count, cps.total_paid
    FROM customer_rental_summary AS crs
    JOIN customer_payment_summary AS cps ON crs.customer_id = cps.customer_id
)
SELECT first_name, last_name, email, rental_count, total_paid, ROUND(total_paid / rental_count, 2) AS average_payment_per_rental
FROM customer_summary
ORDER BY total_paid DESC;