USE sakila;


# 1. Create a view that summarizes rental information for each customer. The view should include the customer's ID, name, email address, and total number of rentals (rental_count)

CREATE VIEW view_rental_summary AS 
(SELECT c.customer_id,concat(first_name," ",last_name) name,email,count(rental_id) rental_count
FROM customer c
INNER JOIN rental r
ON c.customer_id = r.customer_id
GROUP BY 1,2,3);

SELECT * FROM view_rental_summary;





# 2. Create a Temporary Table that calculates the total amount paid by each customer (total_paid). The Temporary Table should use the rental summary view created in Step 1 to join with the payment table and calculate the total amount paid by each customer

CREATE TEMPORARY TABLE temp_payment
SELECT  vrs.*,sum(p.amount) total_paid
FROM view_rental_summary vrs
INNER JOIN payment p
ON vrs.customer_id=p.customer_id
GROUP BY 1,2,3,4;

SELECT * FROM temp_payment;








# 3. Create a CTE that joins the rental summary View with the customer payment summary Temporary Table created in Step 2. The CTE should include the customer's name, email address, rental count, and total amount paid

WITH CTE_cst_payment_summary AS 
(SELECT vrs.name, vrs.email,vrs.rental_count,tp.total_paid
FROM view_rental_summary vrs
INNER JOIN temp_payment tp
ON vrs.customer_id=tp.customer_id)
SELECT *, round(total_paid/rental_count,2) average_payment_per_rental FROM CTE_cst_payment_summary;








  






