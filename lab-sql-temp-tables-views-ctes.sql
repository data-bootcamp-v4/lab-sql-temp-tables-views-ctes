-- =====================================================================
-- LAB | Temporary Tables, Views and CTEs
-- Informe resumen de clientes (base de datos Sakila)
-- =====================================================================

USE sakila;

-- ---------------------------------------------------------------------
-- Paso 1: VIEW con el resumen de alquileres de cada cliente
-- Una vista es una consulta guardada con nombre: se usa como si fuera
-- una tabla, pero no guarda datos, se recalcula cada vez que se consulta.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW rental_summary AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(r.rental_id) AS rental_count
FROM customer AS c
LEFT JOIN rental AS r
    ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email;

-- Comprobación
SELECT * FROM rental_summary LIMIT 10;


-- ---------------------------------------------------------------------
-- Paso 2: TEMPORARY TABLE con el total pagado por cada cliente
-- Una tabla temporal sí guarda los datos, pero solo existe mientras
-- dura la sesión: al cerrar la conexión, se borra sola.
-- ---------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS customer_payment_summary;

CREATE TEMPORARY TABLE customer_payment_summary AS
SELECT
    rs.customer_id,
    SUM(p.amount) AS total_paid
FROM rental_summary AS rs
LEFT JOIN payment AS p
    ON rs.customer_id = p.customer_id
GROUP BY rs.customer_id;

-- Comprobación
SELECT * FROM customer_payment_summary LIMIT 10;


-- ---------------------------------------------------------------------
-- Paso 3: CTE + informe final
-- Una CTE (WITH ...) es una consulta temporal con nombre que solo
-- existe dentro de la consulta en la que se escribe.
-- average_payment_per_rental = total_paid / rental_count
-- (NULLIF evita dividir entre 0 si un cliente no tuviera alquileres)
-- ---------------------------------------------------------------------
WITH customer_summary AS (
    SELECT
        rs.customer_name,
        rs.email,
        rs.rental_count,
        cps.total_paid
    FROM rental_summary AS rs
    JOIN customer_payment_summary AS cps
        ON rs.customer_id = cps.customer_id
)
SELECT
    customer_name,
    email,
    rental_count,
    total_paid,
    ROUND(total_paid / NULLIF(rental_count, 0), 2) AS average_payment_per_rental
FROM customer_summary
ORDER BY total_paid DESC;
