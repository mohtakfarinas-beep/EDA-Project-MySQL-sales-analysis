
/*
=============================================================
Create Database and Tables
=============================================================
Script Purpose:
    Creates a database named 'eda_project'.
=============================================================
*/
/*
CREATE DATABASE eda_project;

USE eda_project;

-- Create customers dimension
CREATE TABLE dim_customers (
    customer_key INT,
    customer_id INT,
    customer_number VARCHAR(50),
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    country VARCHAR(50),
    marital_status VARCHAR(50),
    gender VARCHAR(50),
    birthdate DATE,
    create_date DATE
);


-- Create products dimension
CREATE TABLE dim_products (
    product_key INT,
    product_id INT,
    product_number VARCHAR(50),
    product_name VARCHAR(50),
    category_id VARCHAR(50),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    maintenance VARCHAR(50),
    cost INT,
    product_line VARCHAR(50),
    start_date DATE
);


-- Create sales fact table
CREATE TABLE fact_sales (
    order_number VARCHAR(50),
    product_key INT,
    customer_key INT,
    order_date DATE,
    shipping_date DATE,
    due_date DATE,
    sales_amount INT,
    quantity TINYINT,
    price INT
);


-- Import customers CSV
LOAD DATA LOCAL INFILE
'C:/Users/gold.dim_customers.csv'
INTO TABLE dim_customers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE
'C:/Users/gold.dim_products.csv'
INTO TABLE dim_products
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE
'C:/Users/gold.fact_sales.csv'
INTO TABLE fact_sales
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
-- Database oxploration
Select * from information_schema.tables;
Select * from information_schema.columns
where table_name = 'dim_customers';
*/


                                                -- Dimensions exploration
-- THE COUNTRIES 
Select Distinct country from dim_customers;
-- The categories 
Select distinct category from dim_products;
-- The sub-categories 
Select distinct subcategory from dim_products;

                                                   -- Date exploration
 /*                                                  
update  dim_customers
set birthdate = null
where birthdate < '1900-01-01';

update  dim_customers
set birthdate = null
where birthdate < '1900-01-01';
select * from dim_customers where birthdate is null;                                               
select  * from fact_sales where order_date is null;                                           
   */                                                
Select order_date from fact_sales;
Select Min(order_date), max(order_date) ,
timestampdiff(Year,min(order_date) ,Max(order_date)) years_between
from fact_sales;

-- Oldest customer
Select customer_key, first_name,last_name,min(birthdate) as min_bd from dim_customers
group by customer_key, first_name,last_name
Having min_bd is not null
order by min(birthdate) 
 limit 1;

-- Youngest
Select customer_key, first_name,last_name,max(birthdate) from dim_customers
group by customer_key, first_name,last_name
order by max(birthdate) desc
limit 1 ;

                                                      -- Measures exploration
-- Total sales 
Select Sum(sales_amount) total_sales from fact_sales;
-- How many items are sold
Select Sum(quantity) quantity_sold from fact_sales;
-- The average selling price 
Select Round(avg(price),0) average_price from fact_sales;
-- Total number of orders
Select count(distinct order_number) as Orders from fact_sales;


-- Total number of products
Select count(*) as total_prodacts from dim_products;

-- Total number of customers
Select count(customer_key) as total_customers from dim_customers;

-- Customers that had placed an order 
Select count(distinct customer_key) as total_customers from fact_sales;


                                         -- A report Showing key metrics of the business

Select 'Total sales' as measure_name,Sum(sales_amount) measure_value from fact_sales
Union
Select 'Quantity_sold' as measure_name, Sum(quantity) measure_value from fact_sales 
union
Select 'Average_price' measure_name, Round(avg(price),0) measure_value from fact_sales
union
Select 'Orders' measure_name ,count(distinct order_number) as measure_value from fact_sales
union
Select  'Total_prodacts' measure_name, count(distinct product_key) as measure_value from fact_sales
union
Select  'Total_customers' measure_name, count(customer_key) as measure_value from dim_customers;

                                               -- Magnitude Analysis

-- Total customers by country
Select country,count(distinct customer_key) as Total_customers
fROM dim_customers
group by country
order by Total_customers DESC ;

-- Total customers by gender
Select gender ,count(customer_key) 
From dim_customers
group by gender;

-- Total products by category 
Select category , count(product_key)
From dim_products
group by category;

-- Average cost in every category 
Select category , round(avg(cost),2) average
from dim_products 
group by category
 ;

-- Total revenue for each category 

Select category , Sum(fact_sales.sales_amount) as revenue
from fact_sales join dim_products on fact_sales.product_key = dim_products.product_key
group by category
order by revenue DESC ;


-- Total revenue by each customer
Select customer_key , sum(sales_amount)
From fact_sales
group by customer_key
order by sum(sales_amount) desc ;


-- Total quantity by country

select country, SUM(quantity)
from fact_sales
join dim_customers ON fact_sales.customer_key = dim_customers.customer_key
GROUP BY country;


                                                        -- Ranking analysis

-- Which five products generate the highest revenue
Select *  from (
Select fact_sales.product_key,product_name ,Sum(sales_amount) as sales ,row_number() over( order by Sum(sales_amount) desc) rank_products
From fact_sales join dim_products on fact_sales.product_key = dim_products.product_key
group by product_key,product_name )t 
Where rank_products <= 5;

-- 5 Worst performing products in term of sales
select * from (
Select product_name , Sum(sales_amount), row_number() over (order by Sum(sales_amount)) rank2
From fact_sales join dim_products on fact_sales.product_key = dim_products.product_key
group by product_name)t
Where rank2 <= 5 ; 

-- Top 10 customers in term of sales
Select * from (
Select dim_customers.customer_key,first_name ,last_name, sum(sales_amount), row_number() over(order by sum(sales_amount) DESC ) customers_rank
from fact_sales join dim_customers on fact_sales.customer_key = dim_customers.customer_key
group by customer_key,first_name ,last_name)t
Where customers_rank <= 10;

-- 5 CUSTOMERS WITH THE FEWEST ORDER  PLACED
Select dim_customers.customer_key, first_name ,last_name, count(distinct order_number) orders, row_number() over(order by count(distinct order_number) ) customers_rank2
from fact_sales join dim_customers on fact_sales.customer_key = dim_customers.customer_key
group by dim_customers.customer_key, first_name ,last_name
Limit 5
;

  -- Over time analysis --
Select 
Year(order_date) years,
month(order_date) mounths , 
Sum(sales_amount ) sales,
Count(distinct customer_key) as nmber_of_customers ,
Sum(quantity) as items_sold
from fact_sales
Where order_date is not null
Group by year(order_date) ,month(order_date)
order by year(order_date);


-- Cumulative analysis ------

Select  years,sales, 
Sum(sales) over(order by years) running_totalsales,
AVG(aveg) over(order by years) running_avgsales
from(
Select
year( order_date) years,
Sum(sales_amount) sales,
avg(sales_amount) aveg
 from fact_sales
 Where order_date is not null
 group by year( order_date) )y;


-- Analyze the yearly performance of products by comparing each product sales to both its average sales performance and the previous year sales
Select *,
Lag(sales) over (partition by product_name order by years  ) previous_year_sales,
sales- Lag(sales) over (partition by product_name order by years  ) as diff_sales,
Case when sales > Lag(sales) over (partition by product_name order by years  ) then 'Increase'
      when sales < Lag(sales) over (partition by product_name order by years  ) then 'Decrease'
      else 'No change'end sales_change,
avg(sales) over(partition by product_name ) as Average_sales,
 (sales- AVG(sales) over(partition by product_name )) as diff_avg,
 Case when (sales- AVG(sales) over(partition by product_name )) > AVG(sales) over(partition by product_name ) then 'Above average'
      when (sales- AVG(sales) over(partition by product_name )) < AVG(sales) over(partition by product_name ) then 'below average'
      else 'Avg'end Avg_change
from(
Select  product_name,year(order_date) years,
SUM(sales_amount) sales
from fact_sales
join dim_products on fact_sales.product_key = dim_products.product_key
where order_date is not null

group by product_name,year(order_date))y;

-- Which categories contribute the most to overall sales

With category_sales as (
select category, sum(sales_amount) sales 
from dim_products p
join fact_sales s on p.product_key = s.product_key 
group by category 
)
Select * ,

 concat(round(sales / Sum(sales) over()  * 100,1),'%') as sales_percentage
from category_sales
order by sales_percentage desc  ;


--  segment the products into cost rage and count how many products fall into each segment
-- so basically here wr are turning a measure which the cost into a dimention to segment our products

With product_segments as (
Select product_key, product_name, cost,
case when cost < 100 then 'below 100'
     when cost between 100 and 500 then '100-500'
     when cost between 500 and 1000 then '500-1000'
     else 'above 1000' end cost_seg
From dim_products )

select cost_seg,count(product_key) as number_of_product
from product_segments
group by cost_seg;



/* group customers into three segements based on their spending behavior
 - VIP : customres with at leatst 12 months of history and spending more then 5000 $
 -Regular :customres with at leatst 12 months of history and spending  5000 $ or less
 new : customers wth a lifespan less than 12 months
 and find the total number of customers by each group */
 With customers_segments as (
 select s.customer_key,first_name,last_name ,
 SUM(sales_amount) as sales,
 TIMESTAMPDIFF(month,min(order_date),max(order_date)) as months
 from fact_sales s
 left join dim_customers c on s.customer_key = c.customer_key 
 group by customer_key,first_name,last_name )
 
 
 select segments,
 count(customer_key) as the_number_for_each_segment
 from(
 Select customer_key, 
 case when months >= 12 and sales > 5000 then 'VIP'
      when months >= 12 and sales < 5000 then 'regular'
      else 'new' end as segments
 from customers_segments)l
 group by segments
 order by count(customer_key);
 
 -- A customer report 
 
 WITH base_query as (
 Select 
 order_number,
 order_date,
 product_key,
 sales_amount,
 quantity,
 s.customer_key,
 customer_number,
 concat( first_name,' ',last_name) full_name,
 TIMESTAMPDIFF(year, birthdate,Now()) age
 From fact_sales s 
 left join dim_customers c 
 on s.customer_key = c.customer_key
 where order_date is not null ),
 
  customer_agg as (
 Select customer_key,full_name,customer_number,age,
 Count(distinct order_number) total_orders,
 Sum(sales_amount) total_sales,
 Sum(quantity) total_quantity,
 count(Distinct product_key) total_products,
 TIMESTAMPDIFF(month,min(order_date),max(order_date)) as lifespan,
 Max(order_date) last_order
 From base_query
 group by customer_key,full_name,customer_number,age)
 
 
 Select 
 customer_key, 
 full_name, 
 age,
 customer_number,
  total_orders, 
  total_sales,
  total_quantity,
  total_products,
  lifespan,
  case when lifespan >= 12 and total_sales > 5000 then 'VIP'
      when lifespan >= 12 and total_sales < 5000 then 'regular'
      else 'new' end as segments,
   TIMESTAMPDIFF(month,last_order,now()) months_since_last_order,
   case when tital_sales = 0 then 0
        else toal_sales/total_orders 
        end as avg_order_value
 from customer_agg;
 
 
 
 
 
