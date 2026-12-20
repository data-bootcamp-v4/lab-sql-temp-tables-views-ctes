use sakila; 
#1 
select * from rental; # rental id, customer id, 
select * from customer; # customer id, first name , last name, email, address id

create view RentalSummary as 
select 
c.customer_id as ID,
concat(c.first_name, ' ' ,c.last_name) as Name, 
c.email as Email, 
count(r.rental_id) as RentalCount 
from customer as c
left join rental as r on r.customer_id = c.customer_id 
group by c.customer_id, c.email ; 

#2
select * from payment; 

create temporary table TotalPaid as (
select 
sum(p.amount) as TotalPayment, 
rs.ID as CustomerID
from RentalSummary as rs
left join payment as p on rs.ID = p.customer_id
group by rs.ID );

#3
with CustomerSummaryCTE as (
select 
rs.Name,
rs.Email, 
rs.RentalCount, 
tp.TotalPayment
from RentalSummary as rs 
left join TotalPaid as tp on rs.ID = tp.CustomerID
)
select 
Name, 
Email, 
RentalCount, 
TotalPayment, 
round( TotalPayment/ RentalCount, 2) as AvgPayment
from CustomerSummaryCTE;

DESCRIBE TotalPaid;








