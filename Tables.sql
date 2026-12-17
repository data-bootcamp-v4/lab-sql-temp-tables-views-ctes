-- First, create a view that summarizes rental information for each customer. The view should include the customer's ID, name, email address, and total number of rentals (rental_count).
USE sakila;

SELECT * FROM customer;
SELECT * FROM payment;
SELECT * FROM rental;
    
CREATE OR REPLACE VIEW view_customer_summary AS (
SELECT C.customer_id, CONCAT(C.first_name," ", C.last_name) AS full_name, C.email, COUNT(R.inventory_id) AS rental_counts
FROM customer as C
JOIN rental as R
ON C.customer_id = R.customer_id
GROUP BY C.customer_id, C.first_name, C.last_name, C.email);

SELECT * FROM view_customer_summary;


-- Next, create a Temporary Table that calculates the total amount paid by each customer (total_paid). 
-- The Temporary Table should use the rental summary view created in Step 1 to join with the payment table and calculate the total amount paid by each customer

DROP TEMPORARY TABLE IF EXISTS total_paid_by_customer;
CREATE TEMPORARY TABLE total_paid_by_customer AS
SELECT 	VCS.customer_id, SUM(P.amount) AS total_paid FROM payment P 
JOIN view_customer_summary VCS
ON VCS.customer_id = P.customer_id
GROUP BY P.customer_id;

SELECT * FROM total_paid_by_customer;

-- Step 3: Create a CTE and the Customer Summary Report
-- Create a CTE that joins the rental summary View with the customer payment summary Temporary Table created in Step 2.
-- The CTE should include the customer's name, email address, rental count, and total amount paid.
-- Next, using the CTE, create the query to generate the final customer summary report, which should include: 
-- customer name, email, rental_count, total_paid and average_payment_per_rental, this last column is a derived column from total_paid and rental_count.

WITH all_info AS (
SELECT VCS.customer_id, VCS.full_name, VCS.email, VCS.rental_counts, TPC.total_paid 
FROM view_customer_summary VCS
JOIN total_paid_by_customer TPC
ON VCS.customer_id = TPC.customer_id)
SELECT full_name, email, rental_counts, total_paid, total_paid/rental_counts AS average_payment_per_rental FROM all_info;


    