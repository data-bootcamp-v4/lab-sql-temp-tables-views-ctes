-- LAB | Temporary Tables, Views and CTEs (base de datos Sakila, MySQL)
-- La tabla temporal solo existe en la sesión actual: ejecuta el script
-- completo en la misma conexión.
USE sakila;

-- Paso 1: vista con el resumen de alquileres de cada cliente
CREATE OR REPLACE VIEW rental_summary AS
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       c.email,
       COUNT(r.rental_id) AS rental_count
FROM customer AS c
LEFT JOIN rental AS r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email;

-- Paso 2: tabla temporal con el total pagado por cada cliente
DROP TEMPORARY TABLE IF EXISTS customer_payment_summary;

CREATE TEMPORARY TABLE customer_payment_summary AS
SELECT rs.customer_id,
       COALESCE(SUM(p.amount), 0) AS total_paid
FROM rental_summary AS rs
LEFT JOIN payment AS p ON rs.customer_id = p.customer_id
GROUP BY rs.customer_id;

-- Paso 3: CTE e informe final de clientes
WITH customer_summary AS (
    SELECT rs.customer_name,
           rs.email,
           rs.rental_count,
           cps.total_paid
    FROM rental_summary AS rs
    INNER JOIN customer_payment_summary AS cps
            ON rs.customer_id = cps.customer_id
)
SELECT customer_name,
       email,
       rental_count,
       total_paid,
       ROUND(total_paid / NULLIF(rental_count, 0), 2) AS average_payment_per_rental
FROM customer_summary
ORDER BY total_paid DESC, customer_name;
