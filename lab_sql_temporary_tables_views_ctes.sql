
 --- TEMPORARY TABLES, VIEWS AND CTEs


USE sakila;


-- STEP 1
-- Create a view summarising rental information
-- for each customer.

CREATE OR REPLACE VIEW rental_summary AS
SELECT customer.customer_id,
    CONCAT(customer.first_name, ' ', customer.last_name) AS customer_name,
    customer.email,
    COUNT(rental.rental_id) AS rental_count
FROM customer
LEFT JOIN rental
    ON customer.customer_id = rental.customer_id
GROUP BY customer.customer_id,
    customer.first_name,
    customer.last_name,
    customer.email;


-- STEP 2
-- Create a temporary table calculating
-- the total amount paid by each customer.

DROP TEMPORARY TABLE IF EXISTS customer_payment_summary;

CREATE TEMPORARY TABLE customer_payment_summary AS
SELECT rental_summary.customer_id,
    COALESCE(SUM(payment.amount), 0) AS total_paid
FROM rental_summary
LEFT JOIN payment
    ON rental_summary.customer_id = payment.customer_id
GROUP BY rental_summary.customer_id;


-- STEP 3
-- Create a CTE and generate the final
-- customer summary report.

WITH customer_summary AS (
    SELECT rental_summary.customer_name,
        rental_summary.email,
        rental_summary.rental_count,
        customer_payment_summary.total_paid
    FROM rental_summary
    INNER JOIN customer_payment_summary
        ON rental_summary.customer_id =
           customer_payment_summary.customer_id
)

SELECT customer_name,
    email,
    rental_count,
    total_paid,
    ROUND(total_paid / NULLIF(rental_count, 0), 2)
        AS average_payment_per_rental
FROM customer_summary;