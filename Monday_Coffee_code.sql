-- Monday Coffee -- Data Analysis

select * from city;
select * from products;
select * from customers;
select * from sales;

-- Q1 coffee consumer count
-- How many people in each city are estimated to consume coffee, given that 25% of the population does?

select city_name,population,(population*0.25) as Estimated_population,city_rank
from city
order by estimated_population desc;

--Q2 Total revenue from coffee sales
-- what is the total revenue generated from coffee sales across cities in the last quarter of 2023?

select sum(s.total) as Total_revenue, c.city_name
from sales s
join customers cs on s.customer_id = cs.customer_id
join city c on cs.city_id = c.city_id
where s.sale_date between '2023-10-01' and '2023-12-31'
group by c.city_name
order by Total_revenue desc;

--Q3 Sales count for each product
-- How many units of each coffee product have been sold

select count(s.sale_id) as Total_units_sold, p.product_name
from sales s
join products p on s.product_id = p.product_id
group by p.product_name
order by Total_units_sold desc;

--Q4 Average sales amount per city
-- what is the average sales amount per customer in each city

select c.city_name, sum(s.total) as total_revenue, count(Distinct cs.customer_id) as Total_cx,
round(sum(s.total)::numeric/count(Distinct cs.customer_id)::numeric,2) as avg_sales_pr_cx
from sales s
join customers cs on s.customer_id = cs.customer_id
join city c on cs.city_id = c.city_id
group by c.city_name
order by avg_sales_pr_cx desc;

--Q5 Top selling product in each city
-- what are the top 3 selling product in each city based on sales volume

WITH cities AS (
    SELECT 
        ci.city_name,
        p.product_name,
        SUM(s.total) AS total_sales,

        DENSE_RANK() OVER (
            PARTITION BY ci.city_name
            ORDER BY SUM(s.total) DESC
        ) AS rank

    FROM sales AS s
    JOIN products AS p 
        ON s.product_id = p.product_id
    JOIN customers AS c 
        ON c.customer_id = s.customer_id
    JOIN city AS ci 
        ON ci.city_id = c.city_id

    GROUP BY ci.city_name, p.product_name
)

SELECT *
FROM cities
WHERE rank <= 3
ORDER BY city_name, rank;

--Q6 Customer segmentation by city
-- how many unique customers are there in each city who have purchased coffee products

select ci.city_name, count(distinct c.customer_id) as unique_cx from city as ci
left join customers as c on c.city_id = ci. city_id
join sales as s on s.customer_id = c.customer_id
where s.product_id<=14
group by ci.city_name;

--Q7 Average sale per rent
-- find each city and their avg sale per customer and avg rent per customer

select c.city_name, count(Distinct cs.customer_id) as Total_cx,
round(sum(s.total)::numeric/count(Distinct cs.customer_id)::numeric,2) as avg_sales_pr_cx,
round(max(c.estimated_rent)::numeric/count(Distinct cs.customer_id)::numeric,2) as avg_rent_pr_cx
from sales s
join customers cs on s.customer_id = cs.customer_id
join city c on cs.city_id = c.city_id
group by c.city_name
order by avg_sales_pr_cx desc;

--Q8 Monthly sales growth
-- calculate the percentage growth or decline in sales over monthly by each city

 with cities as (select ci.city_name,
extract(month from sale_date) as month, 
extract(year from sale_date) as year, 
sum(s.total) as Total_sale
from sales as s 
join customers as c on c.customer_id = s.customer_id
join city as ci on ci.city_id = c.city_id
group by ci.city_name, extract(month from sale_date), extract(year from sale_date)
order by ci.city_name, extract(year from sale_date), extract(month from sale_date)),

ranked as (select * , lag(total_sale) over (partition by city_name order by year) as prev_month_sale
from cities
order by city_name, year, month )

select * , round(total_sale - prev_month_sale)*100.0::numeric/(prev_month_sale)::numeric as growth
from ranked;

--Q9 Market potential analysis
-- Identify top 3 cities based on highest sales, return city name, total sale, total rent, total customers, estimated coffee consumer

select c.city_name, count(Distinct cs.customer_id) as Total_cx, sum(s.total) as Total_sales,
c.estimated_rent as Total_Rent, c.population*0.25 as estimated_coffee_c,
round((sum(s.total)::numeric/count(Distinct cs.customer_id)::numeric),2)as avg_sale_per_cx,
round((c.estimated_rent::numeric /count(Distinct cs.customer_id)::numeric),2) as avg_rent_per_cx
from sales s
join customers cs on s.customer_id = cs.customer_id
join city c on cs.city_id = c.city_id
group by c.city_name,c.estimated_rent,c.population
order by sum(s.total) desc;


/* Recommendations
City 1: PUNE
1. avg_rent_per_customer is very low (294),
2. highest total revenue (1258290),
3. avg_sale_per_customer is also highest (24197).

City 2: Delhi
1. Highest estimated number of coffee consumers, which is 7.7 million,
2. Second highest total customers (68),
3. Average rent per customer (330) is still under 500.

City 3: Jaipur
1. Highest number of customers (69)
2. Lowest average rent per customer (156)
3. 4Th highest total revenue (803450) 









