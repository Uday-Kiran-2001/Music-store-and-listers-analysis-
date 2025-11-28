create database music_db;

use music_db;

SHOW TABLES;

CREATE TABLE Genre (
	genre_id INT PRIMARY KEY auto_increment,
	name VARCHAR(120)
);

CREATE TABLE MediaType (
	media_type_id INT PRIMARY KEY auto_increment,
	name VARCHAR(120)
);

CREATE TABLE Employee (
	employee_id INT PRIMARY KEY auto_increment,
	last_name VARCHAR(120),
	first_name VARCHAR(120),
	title VARCHAR(120),
	reports_to INT,
    levels VARCHAR(255),
	birthdate DATE,
	hire_date DATE,
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100)
);

select count(*) from Employee;

insert into Employee value(9,"Madam","mohan","Senior General Manager",null,"L7","1961-01-26","2016-01-14","1008 Vrinda Ave MT","Edmonton","AB","Canada","T5K 2N1","+1 (780) 428-9482","+1 (780) 428-3457","madan.mohan@chinookcorp.com");

CREATE TABLE Customer (
	customer_id INT PRIMARY KEY auto_increment,
	first_name VARCHAR(120),
	last_name VARCHAR(120),
	company VARCHAR(120),
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100),
	support_rep_id INT,
	FOREIGN KEY (support_rep_id) REFERENCES Employee(employee_id)
);

CREATE TABLE Artist (
	artist_id INT PRIMARY KEY auto_increment,
	name VARCHAR(120)
);

CREATE TABLE Album (
	album_id INT PRIMARY KEY auto_increment,
	title VARCHAR(160),
	artist_id INT,
	FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
);

CREATE TABLE Track (
	track_id INT PRIMARY KEY,
	name VARCHAR(200),
	album_id INT,
	media_type_id INT,
	genre_id INT,
	composer VARCHAR(220),
	milliseconds INT,
	bytes INT,
	unit_price DECIMAL(10,2),
	FOREIGN KEY (album_id) REFERENCES Album(album_id),
	FOREIGN KEY (media_type_id) REFERENCES MediaType(media_type_id),
	FOREIGN KEY (genre_id) REFERENCES Genre(genre_id)
);

SHOW VARIABLES LIKE 'secure_file_priv';

SHOW VARIABLES LIKE 'local_infile';
-- If it's OFF:
SET GLOBAL local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/track.csv'
INTO TABLE track
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price);

select count(*) from Track;
select * from Track;

CREATE TABLE Invoice (
	invoice_id INT PRIMARY KEY auto_increment,
	customer_id INT,
	invoice_date DATE,
	billing_address VARCHAR(255),
	billing_city VARCHAR(100),
	billing_state VARCHAR(100),
	billing_country VARCHAR(100),
	billing_postal_code VARCHAR(20),
	total DECIMAL(10,2),
	FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE InvoiceLine (
	invoice_line_id INT PRIMARY KEY auto_increment,
	invoice_id INT,
	track_id INT,
	unit_price DECIMAL(10,2),
	quantity INT,
	FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

CREATE TABLE Playlist (
 	playlist_id INT PRIMARY KEY auto_increment,
	name VARCHAR(255)
);

CREATE TABLE PlaylistTrack (
	playlist_id INT,
	track_id INT,
	PRIMARY KEY (playlist_id, track_id),
	FOREIGN KEY (playlist_id) REFERENCES Playlist(playlist_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

select * from Genre;
select * from MediaType;
select * from Employee;
select * from Customer;
select * from Artist;
select * from Album;
select * from Track;
select * from Invoice;
select * from InvoiceLine;
select * from Playlist;
select * from PlaylistTrack;

## 1, Who is the senior-most employee based on job title?
select * from Employee order by hire_date asc limit 1;

## 2, Which employees do not have a manager assigned? 

## 3, Which countries have the most invoices?
select billing_country as most_invoices , count(*) as invoices_count from invoice group by billing_country order by invoices_count desc limit 1 ;

## or 

WITH country_counts AS (
  SELECT billing_country, COUNT(*) AS invoices_count
  FROM invoice
  GROUP BY billing_country
),
ranked AS (
  SELECT billing_country, invoices_count,
         RANK() OVER (ORDER BY invoices_count DESC) AS rnk
  FROM country_counts
)
SELECT billing_country AS most_invoices, invoices_count
FROM ranked
WHERE rnk = 1;


## 5,What are the 3 highest single-invoice totals?
select * from Invoice order by total desc limit 3;

## 6, Which city generated the most revenue?
select billing_city , sum(total) as total_revenue from invoice group by billing_city order by total_revenue desc;

## 7,Who is the best customer?
select customer_id , sum(Total) as total_spend from invoice group by customer_id order by total_spend desc limit 1;

##8 , Write a query to return the email, first name, last name, & Genre of all Rock Music listeners. 
## Return your list ordered alphabetically by email starting with A

select * from customer;

select c.first_name , c.last_name , c.email,g.name as genre
from customer c
join invoice i on c.customer_id = i.customer_id
join invoiceLine il on i.invoice_id = il.invoice_id
join track t on t.track_id = il.track_id
join genre g on g.genre_id = t.genre_id
where g.name = "rock"
order by c.email;

##  Let's invite the artists who have written the most rock music in our dataset.
## Write a query that returns the Artist name and total track count of the top 10 rock bands

select a.name as artist_name, count(t.track_id) as total_track_count 
from Artist a
join album al on al.artist_id = a.artist_id
join track t on t.album_id = al.album_id  
join genre g on g.genre_id = t.genre_id
where g.name = "rock"
group by artist_name
order by total_track_count desc
limit 10;

## . Return all the track names that have a song length longer than the average song length.
## - Return the Name and Milliseconds for each track. Order by the song length, with the longest songs listed first

select name , milliseconds from track where milliseconds > (select avg(milliseconds) as avg_track_len from track) order by milliseconds desc ; 

## . Find how much amount is spent by each customer on artists? Write a query to return customer name, artist name and total spent 
select c.first_name|| " " || last_name as customer_name , ar.name as artist_name , sum(il.unit_price * il.quantity) as total_spent
from customer c
join InvoiceLine il on 