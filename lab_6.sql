USE sakila;

CREATE OR REPLACE VIEW customer_rental_summary AS
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) customer_name,
        c.email,
        COUNT(r.rental_id) rental_count
    FROM
        customer c
            LEFT JOIN
        rental r ON c.customer_id = r.customer_id
    GROUP BY c.customer_id , customer_name , c.email;

create temporary table customer_payment_summary as
select crs.customer_id, sum(p.amount) total_paid
from customer_rental_summary crs
left join rental r on crs.customer_id = r.customer_id
left join payment p on r.rental_id = p.rental_id
group by crs.customer_id;

with customer_summary as (
    select crs.customer_name, crs.email, crs.rental_count, cps.total_paid
    from customer_rental_summary crs
    join customer_payment_summary cps on crs.customer_id = cps.customer_id
)
select customer_name, email, rental_count, total_paid, round(total_paid / rental_count, 2) average_payment_per_rental
from customer_summary;\