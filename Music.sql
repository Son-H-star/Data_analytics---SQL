#Q1: Who is the senior most employee based on job title? 

select * from employee;

select concat(first_name, " ", last_name) as name,
	levels
from employee
order by levels desc
limit 1;

/* Q2: Which countries have the most Invoices? */
select billing_country , count(*)
from invoice
group by billing_country
order by count(*) desc
;


/* Q3: What are top 3 values of total invoice? */

select total
from invoice
order by total desc
limit 3 ;


/* Q4: Which city has the best customers? We would like to throw a promotional Music Festival in the city we made the most money. 
Write a query that returns one city that has the highest sum of invoice totals. 
Return both the city name & sum of all invoice totals */

select billing_city, sum(total) as total_invoice
from invoice 
group by billing_city
order by total_invoice desc
limit 1;


/* Q5: Who is the best customer? The customer who has spent the most money will be declared the best customer. 
Write a query that returns the person who has spent the most money.*/

select * from customer;
select * from invoice;

select concat(c.first_name," ", c.last_name) as cust_name,
	sum(i.total) as total_money
from customer as c
join invoice as i
on c.customer_id = i.customer_id
group by cust_name
order by total_money Desc
limit 1;

/* Question Set 2 - Moderate */

/* Q1: Write query to return the email, first name, last name, & Genre of all Rock Music listeners. 
Return your list ordered alphabetically by email starting with A. */

select * from genre;
select * from customer;

select c.email, c.first_name, c.last_name, g.name
from customer as c
join invoice as i
on c.customer_id = i.customer_id
join invoice_line as il
on i.invoice_id = il.invoice_id
join track as t
on il.track_id = t.track_id
join genre as g
on t.genre_id = g.genre_id
where g.name = "Rock"
order by c.email ASC;

/* Q2: Let's invite the artists who have written the most rock music in our dataset. 
Write a query that returns the Artist name and total track count of the top 10 rock bands. */

select * from artist;
select * from track;
select * from album2;
select * from genre;
 
select  a.name, count(a.artist_id) as track_count
from track as t
join album2 as a2 on t.album_id = a2.album_id
join artist as a on a.artist_id = a2.artist_id
join genre as g on g.genre_id = t.genre_id
where g.name = "Rock"
group by a.name
order by track_count Desc
limit 10;

/* Q3: Return all the track names that have a song length longer than the average song length. 
Return the Name and Milliseconds for each track. Order by the song length with the longest songs listed first. */

select * from track;
select name, milliseconds
from track
where milliseconds > (select avg(milliseconds) from track)
order by milliseconds desc;


/* Question Set 3 - Advance */

/* Q1: Find how much amount spent by each customer on artists? Write a query to return customer name, artist name and total spent */

/* Steps to Solve: First, find which artist has earned the most according to the InvoiceLines. Now use this artist to find 
which customer spent the most on this artist. For this query, you will need to use the Invoice, InvoiceLine, Track, Customer, 
Album, and Artist tables. Note, this one is tricky because the Total spent in the Invoice table might not be on a single product, 
so you need to use the InvoiceLine table to find out how many of each product was purchased, and then multiply this by the price
for each artist. */

select * from customer;
select * from invoice;
select * from invoice_line;
select * from track;
select * from artist;

WITH best_selling_artist AS (
	SELECT artist.artist_id AS artist_id, artist.name AS artist_name, SUM(invoice_line.unit_price*invoice_line.quantity) AS total_sales
	FROM invoice_line
	JOIN track ON track.track_id = invoice_line.track_id
	JOIN album2 ON album2.album_id = track.album_id
	JOIN artist ON artist.artist_id = album2.artist_id
	GROUP BY 1,2
	ORDER BY 3 DESC
)
select c.customer_id, c.first_name, c.last_name, bsa.artist_name, SUM(il.unit_price*il.quantity) AS amount_spent
FROM invoice i
JOIN customer c ON c.customer_id = i.customer_id
JOIN invoice_line il ON il.invoice_id = i.invoice_id
JOIN track t ON t.track_id = il.track_id
JOIN album2 alb ON alb.album_id = t.album_id
JOIN best_selling_artist bsa ON bsa.artist_id = alb.artist_id
GROUP BY 1,2,3,4
ORDER BY 5 DESC;

/* Q2: We want to find out the most popular music Genre for each country. We determine the most popular genre as the genre 
with the highest amount of purchases. Write a query that returns each country along with the top Genre. For countries where 
the maximum number of purchases is shared return all Genres. */

select * from genre;
select * from invoice;
select * from invoice_line;
select * from track;

with cte as
(
select g.name as genre_name, count(il.quantity) as total_purchase, i.billing_country,
ROW_NUMBER() OVER(PARTITION BY i.billing_country ORDER BY COUNT(il.quantity) DESC) AS RowNo 
from genre as g
join track as t on g.genre_id = t.genre_id
join invoice_line as il on il.track_id = t.track_id
join invoice as i on i.invoice_id = il.invoice_id
group by 1, 3
order by 2 desc,i.billing_country asc 
)
select * from cte 
where RowNo <=1;

/* Q3: Write a query that determines the customer that has spent the most on music for each country. 
Write a query that returns the country along with the top customer and how much they spent. 
For countries where the top amount spent is shared, provide all customers who spent this amount. */

select * from customer;
select * from invoice;

with cte as (
select concat(customer.first_name," ", customer.last_name) as cust_name,
	customer.country,
    sum(invoice.total),
    row_number() over (partition by customer.country order by sum(invoice.total)) as rn
from customer
join invoice
on customer.customer_id = invoice .customer_id
group by customer.country, cust_name
order by sum(invoice.total) desc, customer.country asc
)

select * from cte 
where rn = 1;
 





