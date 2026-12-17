Use sakila;

-- Creating a Customer Summary Report
-- In this exercise, you will create a customer summary report that summarizes key information about 
-- customers in the Sakila database, including their rental history and payment details. The report will 
-- be generated using a combination of views, CTEs, and temporary tables.


-- First, create a view that summarizes rental information for each customer. The view should include the 
-- customer's ID, name, email address, and total number of rentals (rental_count).

CREATE VIEW cs_rental as(
	Select customer.customer_id, first_name, email, COUNT(rental.rental_id) as rental_count
    From customer
    Inner join rental
    On customer.customer_id = rental.customer_id
    Group by customer.customer_id
    );

SELECT * FROM cs_rental;


-- Next, create a Temporary Table that calculates the total amount paid by each customer (total_paid). 
-- The Temporary Table should use the rental summary view created 
-- in Step 1 to join with the payment table and calculate the total amount paid by each customer.

CREATE TEMPORARY TABLE total_amount_paid as (
	Select cs_rental.customer_id, SUM(payment.amount) as total_paid
    From cs_rental
    Inner join payment
    On cs_rental.customer_id = payment.customer_id
    Group by cs_rental.customer_id
    );
    
    SELECT * FROM total_amount_paid;
    
-- Step 3: Create a CTE and the Customer Summary Report
-- Create a CTE that joins the rental summary View with the customer payment summary Temporary Table 
-- created in Step 2. The CTE should include the customer's name, email address, rental count, and total amount paid.

WITH customer_summary_report AS(
	Select first_name, email, rental_count, total_paid
    From cs_rental
    Inner join total_amount_paid
    On cs_rental.customer_id = total_amount_paid.customer_id
    )
    Select first_name, email, rental_count, total_paid,
    total_paid / rental_count AS average_payment_per_rental
    From customer_summary_report;






