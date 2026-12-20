USE sakila;
-- Step 1: Create a View
-- First, create a view that summarizes rental information for each customer. 
-- The view should include the customer's ID, name, email address, and total number of rentals (rental_count).
DROP VIEW rental_information;


CREATE VIEW rental_information AS 
SELECT c.customer_id, c.first_name , c.last_name ,c.email , COUNT(rental_id) As rental_count
FROM customer AS c LEFT JOIN rental AS r
ON c.customer_id=r.customer_id GROUP BY c.customer_id ;

SELECT * FROM rental_information;


--  Step 2: Create a Temporary Table
-- Next, create a Temporary Table that calculates the total amount paid by each customer (total_paid). 
-- The Temporary Table should use the rental summary view created in Step 1 
-- to join with the payment table and calculate the total amount paid by each customer.

CREATE TEMPORARY TABLE calculate_total_amount As 
SELECT  ri.customer_id ,SUM(p.amount) As total_paid
FROM payment As p 
RIGHT JOIN rental_information As ri
ON p.customer_id = ri.customer_id
GROUP BY  ri.customer_id;

SELECT * FROM calculate_total_amount;


-- Create a CTE and the Customer Summary Report
-- Create a CTE that joins the rental summary View with the customer payment summary Temporary Table created in Step 2.
-- The CTE should include the customer's name, email address, rental count, and total amount paid.


-- Next, using the CTE, create the query to generate the final customer summary report,
-- which should include: customer name, email, rental_count, total_paid and average_payment_per_rental, 
-- this last column is a derived column from total_paid and rental_count.

WITH customer_summary_cte AS (
    SELECT
        ri.first_name,
        ri.last_name,
        ri.email,
        ri.rental_count,
        cta.total_paid
    FROM rental_information AS ri
    LEFT JOIN calculate_total_amount AS cta
        ON ri.customer_id = cta.customer_id
)
SELECT
    first_name,
    last_name,
    email,
    rental_count,
    total_paid,
    ROUND(total_paid / NULLIF(rental_count, 0), 2) AS average_payment_per_rental
FROM customer_summary_cte;


