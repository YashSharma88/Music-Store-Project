CREATE DATABASE MUSIC_STORE_PROJECT;

USE MUSIC_STORE_PROJECT;

# QUE-1. WE WANT TO ASSIGN AN SENIOR EMPLOYEE TO LEAD THAT PROJECT, WHO IS THE SENIOR MOST EMPLOYEE BASED ON JOB TITLE?

SELECT * FROM music_store_project.employee;

SELECT title,first_name,last_name,email FROM music_store_project.employee
ORDER BY levels desc
LIMIT 1;

# QUE-2. WHICH COUNTRY IS MOST NUMBER OF INVOICES?

SELECT * FROM music_store_project.employee;

SELECT COUNT(*) as count,billing_country FROM music_store_project.invoice
group by billing_country
order by count desc
LIMIT 1;

# QUE-3. WHAT IS VALUE OF TOP 3 INVOICES?

SELECT * FROM music_store_project.invoice
ORDER BY total DESC
LIMIT 3;

#  QUE-4. WE WOULD LIKE TO THROW A PROMOTIONAL MUSIC FESTIVAL IN THE CITY WE MADE THE MOST MONEY. WHICH CITY HAS THE BEST CUSTOMERS?

SELECT BILLING_CITY,SUM(TOTAL) AS TOTAL_VALUES FROM music_store_project.invoice
GROUP BY billing_city
ORDER BY TOTAL_VALUES DESC
LIMIT 1;

# QUE-5. WHO IS THE BEST CUSTOMER? THE CUSTOMER WHO HAS SPENT THE MOST MONEY WILL BE DECLARED THE BEST CUSTOMER?

USE MUSIC_STORE_PROJECT;
SELECT CUSTOMER.CUSTOMER_ID,first_name,last_name, sum(total) as Amount FROM music_store_project.customer
JOIN INVOICE ON CUSTOMER.CUSTOMER_ID=INVOICE.CUSTOMER_ID
GROUP BY CUSTOMER.CUSTOMER_ID, first_name, last_name       # Agreegate function(sum,min,max...) ke sath non agreegate function(like name) sath me use nhi kr sakte jaise select function k sath kiya h.
ORDER BY Amount DESC
LIMIT 1; 

# QUE-6. DETAILS OF CUSTOMERS WHO LISTENS ROCK MUSIC.

SELECT distinct first_name,last_name,email FROM music_store_project.customer
JOIN invoice ON customer.customer_id=invoice.customer_id
JOIN invoice_line ON invoice.invoice_id=invoice_line.invoice_id
WHERE track_id IN(
	select track_id from music_store_project.track
	JOIN genre ON track.genre_id=genre.genre_id
	WHERE genre.name like "ROCK"
);

select * from music_store_project.track
JOIN genre ON track.genre_id=genre.genre_id
WHERE genre.name like "ROCK";

# QUE-7. LET'S INVITE THE ARTISTS WHO HAVE WRITTEN THE MOST ROCK MUSIC IN OUR DATASET.

SELECT artist.artist_id, artist.name AS artist_name, genre.name AS genre, album.title, COUNT(artist.artist_id) AS No_Of_Songs FROM music_store_project.artist
JOIN album ON artist.artist_id=album.artist_id
JOIN track ON album.album_id=track.album_id
JOIN genre ON track.genre_id=genre.genre_id
WHERE genre.name like 'ROCK'
GROUP BY artist.artist_id, artist.name, genre.name, album.title
ORDER BY No_Of_Songs DESC
LIMIT 3;

# QUE-8. WE WANT TO FIND OUT THE MOST POPULAR MUSIC GENRE FOR EACH COUNTRY?

WITH popular_genre AS
(SELECT invoice.billing_country, count(invoice_line.quantity) AS quantity, genre.name AS genre, 
row_number() OVER (PARTITION BY INVOICE.BILLING_COUNTRY ORDER BY COUNT(INVOICE_LINE.QUANTITY) DESC) AS row_num FROM music_store_project.invoice_line
JOIN INVOICE ON invoice.invoice_id=invoice_line.invoice_id
JOIN CUSTOMER ON customer.customer_id=invoice.customer_id
JOIN TRACK ON track.track_id=invoice_line.track_id
JOIN GENRE ON track.genre_id=genre.genre_id
GROUP BY invoice.billing_country,genre.name
ORDER BY quantity DESC)

SELECT * FROM popular_genre WHERE row_num<=1;

# QUE-9. WE WANT TO GIVE GIFTS TO TOP CUSTOMER SO DETERMINE WHICH CUSTOMER HAS SPENT THE MOST ON MUSIC FOR EACH COUNTRY?

WITH customer AS
(SELECT customer.customer_id,first_name,last_name,invoice.billing_country AS country, customer.email, SUM(invoice.total) AS Total_Spend, 
row_number() over (partition by invoice.billing_country ORDER BY SUM(invoice.total) DESC) AS row_num FROM music_store_project.customer
JOIN INVOICE ON customer.customer_id=invoice.customer_id
GROUP BY 1,2,3,4,5   # 1(customer.customer_id), 2(customer.first_name), 3(customer.last_name), 4(invoice.billing_country), 5(customer.email) ------> COLUMN NUMBER
ORDER BY 4, 5 DESC)

SELECT * FROM customer WHERE row_num=1;