USE sakila;
SELECT * FROM customer;
SELECT * FROM rental;
SELECT * FROM payment;

#1 create a view
CREATE OR REPLACE VIEW view_customer_sum AS
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       c.email,
       COUNT(r.rental_id) AS rental_count
FROM customer c
LEFT JOIN rental r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email;

#2 create temporary table
CREATE TEMPORARY TABLE customer_payment_summary AS
SELECT v.customer_id,
       SUM(p.amount) AS total_paid
FROM view_customer_sum v
JOIN payment p
ON v.customer_id = p.customer_id
GROUP BY v.customer_id;

-- Check
SELECT * FROM customer_payment_summary;

#3 create CTE
WITH customer_summary AS (
    SELECT v.customer_name,
           v.email,
           v.rental_count,
           t.total_paid
    FROM view_customer_sum v
    JOIN customer_payment_summary t ON v.customer_id = t.customer_id
)
SELECT customer_name,
       email,
       rental_count,
       total_paid,
       ROUND(total_paid / rental_count, 2) AS average_payment_per_rental
FROM customer_summary
ORDER BY customer_name;