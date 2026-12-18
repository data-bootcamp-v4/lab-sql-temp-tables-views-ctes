show full tables;
# Tables
SELECT * FROM rental;
SELECT * FROM customer;
SELECT * FROM payment;
#SELECT * FROM 

# VIEWs
SELECT * FROM customer_list;
SELECT * FROM sales_by_film_category;
SELECT * FROM sales_by_store;

-- ==================== CHALLENGE ====================
# Step 1
-- Create a view that summarizes rental information for each customer
-- The view should include the customer's ID, name, email address, and total number of rentals (rental_count)
#filter for the ones active?

SELECT customer_id, CONCAT(first_name, " " ,last_name) Name_ , email email_address
FROM customer;

SELECT customer_id, COUNT(rental_id) FROM rental;


#COUNT () AS total_number_of_rentals

CREATE VIEW customer_rental_info AS
SELECT c.customer_id, CONCAT(c.first_name, " " ,c.last_name) Name_ , c.email email_address, COUNT(r.rental_id) rentals
FROM customer c
JOIN rental r ON r.customer_id=c.customer_id
GROUP BY c.customer_id, Name_, email_address;

SELECT * FROM customer_rental_info;

# Step 2
-- Create a Temporary Table that calculates the total amount paid by each customer (total_paid)
-- The Temporary Table should use the rental summary view created in Step 1 to join with the payment table and calculate the total amount paid by each customer

#DROP TEMPORARY TABLE Customer_total_paid_amount;

CREATE TEMPORARY TABLE Customer_total_paid_amount AS
SELECT cri.customer_id, cri.name_, cri.email_address, cri.rentals, SUM(p.amount) total_amount_paid
FROM customer_rental_info cri
JOIN payment p ON p.customer_id = cri.customer_id
GROUP BY cri.customer_id, cri.name_, cri.email_address, cri.rentals;

SELECT * FROM Customer_total_paid_amount;

# Step 3
-- Create a CTE that joins the rental summary View with the customer payment summary Temporary Table created in Step 2
-- The CTE should include the customer's name, email address, rental count, and total amount paid

WITH customer_rental_summary AS
(SELECT cri.name_, cri.email_address,  cri.rentals, ctp.total_amount_paid
FROM customer_rental_info cri
JOIN Customer_total_paid_amount ctp ON ctp.customer_id=cri.customer_id)

SELECT name_, email_address, rentals, total_amount_paid, ROUND(total_amount_paid / rentals, 2) AS average_payment_per_rental
FROM customer_rental_summary
ORDER BY name_;


-- Next, using the CTE, create the query to generate the final customer summary report, which should include:
-- customer name, email, rental_count, total_paid
-- and average_payment_per_rental, this last column is a derived column from total_paid and rental_count

WITH customer_rental_summary AS
(SELECT cri.name_, cri.email_address, cri.rentals, ctp.total_amount_paid
FROM customer_rental_info cri
JOIN Customer_total_paid_amount ctp ON ctp.customer_id = cri.customer_id)

SELECT name_ AS customer_name, email_address AS email, rentals AS rental_count, total_amount_paid AS total_paid, ROUND(total_amount_paid / rentals, 2) AS average_payment_per_rental
FROM customer_rental_summary
ORDER BY customer_name;
