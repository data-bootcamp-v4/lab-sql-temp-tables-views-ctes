-- In this exercise, you will create a customer summary report that summarizes key information about customers in the Sakila database, including their rental history and payment details.
--  The report will be generated using a combination of views, CTEs, and temporary tables.

-- - Step 1: Create a View

-- First, create a view that summarizes rental information for each customer. The view should include the customer's ID, name, email address, and total number of rentals (rental_count).
CREATE VIEW customer_rental_information AS
	SELECT c.customer_id, c.first_name, c.last_name, c.email, COUNT(r.rental_id) AS rental_count
    FROM customer AS c
    INNER JOIN rental AS r
    ON c.customer_id = r.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, c.email;
 SELECT*
 FROM customer_rental_information
 limit 10;

-- - Step 2: Create a Temporary Table

-- Next, create a Temporary Table that calculates the total amount paid by each customer (total_paid).
-- The Temporary Table should use the rental summary view created in Step 1 to join with the payment table and calculate the total amount paid by each customer.
CREATE TEMPORARY TABLE total_paid AS
	SELECT c.customer_id, c.first_name, c.last_name, c.email, c.rental_count, SUM(p.amount) AS total_paid
    FROM customer_rental_information AS c
	INNER JOIN payment AS p
    ON c.customer_id = p.customer_id
    INNER JOIN rental AS r
    ON p.rental_id = r.rental_id
    GROUP BY  c.customer_id;
Select *
FROM total_paid
LIMIT 10;




    
-- - Step 3: Create a CTE and the Customer Summary Report

-- Create a CTE that joins the rental summary View with the customer payment summary Temporary Table created in Step 2. 
-- The CTE should include the customer's name, email address, rental count, and total amount paid. 
WITH customer_rental_information AS (
	SELECT c.customer_id, c.first_name, c.last_name, c.email, COUNT(r.rental_id) AS rental_count
    FROM customer AS c
    INNER JOIN rental AS r
    ON c.customer_id = r.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, c.email),
total_paid AS (
SELECT c.customer_id, c.first_name, c.last_name, c.email, c.rental_count, SUM(p.amount) AS total_paid
    FROM customer_rental_information AS c
	INNER JOIN payment AS p
    ON c.customer_id = p.customer_id
    INNER JOIN rental AS r
    ON p.rental_id = r.rental_id
    GROUP BY  c.customer_id )
SELECT cri.customer_id, CONCAT(cri.first_name,' ', cri.last_name) AS "customer's name" , cri.email, cri.rental_count, tp.total_paid, ROUND(total_paid/cri.rental_count,2) AS average_payment_per_rental
FROM customer_rental_information AS cri
INNER JOIN total_paid AS tp
    ON cri.customer_id = tp.customer_id
ORDER BY cri.customer_id, cri.first_name, cri.last_name, cri.email DESC;
    
    

-- Next, using the CTE, create the query to generate the final customer summary report, which should include: customer name, email, rental_count, total_paid and average_payment_per_rental,
--  this last column is a derived column from total_paid and rental_count.