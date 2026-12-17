USE sakila;

CREATE VIEW customer_rental_summary AS (
	SELECT c.customer_id, c.first_name, c.last_name, c.email, COUNT(*) rental_count
	FROM customer c
	JOIN rental r
		ON c.customer_id = r.customer_id
	GROUP BY c.customer_id
);

SELECT * FROM customer_rental_summary;

CREATE TEMPORARY TABLE customer_payment_summary AS (
	SELECT crs.customer_id, SUM(p.amount) total_paid 
	FROM customer_rental_summary crs
	JOIN payment p
		ON crs.customer_id = p.customer_id
	GROUP BY crs.customer_id
);

SELECT * FROM customer_payment_summary;

WITH customer_summary AS (
	SELECT crs.customer_id, crs.first_name, crs.last_name, crs.email, crs.rental_count, cps.total_paid
	FROM customer_rental_summary crs
	JOIN customer_payment_summary cps
		ON crs.customer_id = cps.customer_id
)
SELECT *, 
ROUND(cs.total_paid / cs.rental_count, 2) average_payment_per_rental
FROM customer_summary cs;










