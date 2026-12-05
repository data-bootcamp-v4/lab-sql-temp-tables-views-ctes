-- Creating a Customer Summary Report

-- In this exercise, you will create a customer summary report that summarizes key information about customers in the Sakila database, including their rental history and payment details. The report will be generated using a combination of views, CTEs, and temporary tables.
USE sakila;
-- Step 1: Create a View
-- First, create a view that summarizes rental information for each customer. The view should include the customer's ID, name, email address, and total number of rentals (rental_count).
DROP VIEW rental_information;

CREATE VIEW rental_information AS 
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name, email, COUNT(r.rental_id) AS total_num_rentals
FROM customer as c
JOIN rental AS r 
ON c.customer_id=r.customer_id
GROUP BY customer_id; 

SELECT * FROM rental_information;

-- Step 2: Create a Temporary Table
-- Next, create a Temporary Table that calculates the total amount paid by each customer (total_paid). 
-- The Temporary Table should use the rental summary view created in Step 1 to join with the payment table and calculate the total amount paid by each customer.
CREATE TEMPORARY TABLE customer_payment_summary AS
SELECT ri.customer_id, ri.customer_name, ri.total_num_rentals, SUM(p.amount) AS total_paid
FROM rental_information AS ri
JOIN payment as p
ON p.customer_id=ri.customer_id
GROUP BY ri.customer_id;
SELECT * FROM customer_payment_summary;

-- Step 3: Create a CTE and the Customer Summary Report
-- Create a CTE that joins the rental summary View with the customer payment summary Temporary Table created in Step 2. 
-- The CTE should include the customer's name, email address, rental count, and total amount paid.
WITH customer_summary_report AS (
SELECT ri.customer_name, ri.email, ri.total_num_rentals, csp.total_paid
FROM rental_information AS ri
JOIN customer_payment_summary AS csp
ON csp.customer_id = ri.customer_id
)
SELECT csr.customer_name, csr.email, csr.total_num_rentals,csr.total_paid
FROM customer_summary_report AS csr

ORDER BY csr.total_paid DESC;


-- Next, using the CTE, create the query to generate the final customer summary report, which should include: 
-- customer name, email, rental_count, total_paid and average_payment_per_rental, this last column is a derived column from total_paid and rental_count.

WITH customer_summary_report AS (
SELECT ri.customer_name, ri.email, ri.total_num_rentals, csp.total_paid
FROM rental_information AS ri
JOIN customer_payment_summary AS csp
ON csp.customer_id = ri.customer_id
)
SELECT customer_name, email, total_num_rentals, total_paid, ROUND((total_paid/total_num_rentals),2) AS avg_payment_per_rental
FROM customer_summary_report;
