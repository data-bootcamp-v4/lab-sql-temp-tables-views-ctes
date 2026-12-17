use sakila;

select * from rental;

select c.customer_id, concat(c.first_name, " ", c.last_name) as full_name, c.email, count(r.rental_id) as rental_count
from customer as c
left join rental as r
on c.customer_id = r.customer_id
group by c.customer_id;


-- step 1
create view view_customer_rental_summary as (
	select c.customer_id, concat(c.first_name, " ", c.last_name) as full_name, c.email, count(r.rental_id) as rental_count
	from customer as c
	left join rental as r
	on c.customer_id = r.customer_id
	group by c.customer_id);


-- step 2
select * from payment;
select * from view_customer_rental_summary;

create temporary table total_amount_paid_by_customer as (
	select customer_id, sum(amount) as total_paid 
    from payment
    group by customer_id);
    

select v.*, t.total_paid
from view_customer_rental_summary as v
left join total_amount_paid_by_customer as t
on v.customer_id = t.customer_id;


-- step 3
with cte_total_amount_paid_by_customer as (
	select customer_id, sum(amount) as total_paid 
    from payment
    group by customer_id)

select v.*, t.total_paid
from view_customer_rental_summary as v
left join cte_total_amount_paid_by_customer as t
on v.customer_id = t.customer_id;



with cte_total_amount_paid_by_customer as (
	select customer_id, sum(amount) as total_paid, round(avg(amount),2) as avg_paid 
    from payment
    group by customer_id)

select v.*, t.total_paid, t.avg_paid
from view_customer_rental_summary as v
left join cte_total_amount_paid_by_customer as t
on v.customer_id = t.customer_id;


