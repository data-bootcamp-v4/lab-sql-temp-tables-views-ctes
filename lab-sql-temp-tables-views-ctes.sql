USE sakila;

-- 1.
CREATE VIEW rental_summary AS
SELECT c.customer_id,CONCAT(c.first_name," ",c.last_name) AS customer_name,c.email,COUNT(r.rental_id) AS rental_count
FROM customer AS c
JOIN rental AS r
ON c.customer_id = r.customer_id
GROUP BY c.customer_id
ORDER BY rental_count;

SELECT *
from rental_summary;

-- 2.

CREATE TEMPORARY TABLE payment_summary AS
SELECT r.customer_id, SUM(p.amount) AS total_paid
FROM rental_summary AS rs
JOIN rental AS r 
ON rs.customer_id = r.customer_id
JOIN payment AS p 
ON r.rental_id = p.rental_id
GROUP BY r.customer_id;


SELECT *
from payment_summary;

-- 3.

WITH rental_and_payments AS(
SELECT rs.customer_name, rs.email, rs.rental_count, ps.total_paid
FROM rental_summary AS rs
JOIN payment_summary AS ps
ON rs.customer_id = ps.customer_id)
SELECT customer_name, email, rental_count, total_paid, (total_paid/rental_count) AS average_payment_per_rental
FROM rental_and_payments
ORDER BY total_paid;


