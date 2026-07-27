/*
Problem Statement:

Target is a globally renowned retailer known for its value, innovation, and guest experience. This project analyzes Target's e-commerce operations in Brazil using a dataset of ~100,000 orders placed between 2016 and 2018.

Acting as a data analyst, the goal is to explore the dataset across customer behavior, sales trends, payments, freight, and delivery performance — and translate those findings into actionable business recommendations that could help Target improve its operations in the Brazilian market.
*/



use olist_ecommerce;

/* Check the structure & characteristics of the dataset.*/

desc products;
describe sellers;
describe payments;
describe orders;
describe order_items;
describe geolocation;
desc customers;

/*Data type of all columns in the "customers" table.*/

SELECT COLUMN_NAME, DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'customers';

/*Get the time range between which the orders were placed.*/

select min(order_purchase_timestamp) as first_date, max(order_purchase_timestamp) as last_date from orders;

/*Count the cities & states of customers who ordered during the given period.*/


select customer_city, customer_state, count(*) as 'total_customers' 
from customers as a 
join orders as b 
on a.customer_id = b.customer_id 
where order_purchase_timestamp between '2017-01-01' and '2017-12-31' 
group by customer_city, customer_state;


/*Identify trends in the number of orders placed over the years.*/

select order_year, sum(total_orders) AS total_orders from
(
    select year(order_purchase_timestamp) AS order_year, count(*) AS total_orders from orders
    group by year(order_purchase_timestamp)
) as a
group by order_year
order by order_year;

/*Detect any monthly seasonality in the number of orders.*/

select month(order_purchase_timestamp) as 'order_month',
count(*) as 'total_orders'
from orders
group by month(order_purchase_timestamp)
order by order_month

/*Determine the time of day when Brazilian customers mostly place orders (Dawn, Morning, Afternoon, or Night).*/

Select case when hour(order_purchase_timestamp) between 0 and 5 then 'Dawn'
when hour(order_purchase_timestamp) between 6 and 11 then 	'Morning'
when hour(order_purchase_timestamp) between 12 and 17 then 'Afternoon'
else 'Night' end as 'time_of_day',
count(*) as 'total_orders'
from orders
group by time_of_day
order by total_orders desc;

/*Month-on-month number of orders placed in each state.*/

select b.customer_state,
year(a.order_purchase_timestamp) as 'order_year',
month(a.order_purchase_timestamp) as 'order_month',
count(*) as total_orders
from orders as a
join customers as b
on a.customer_id = b.customer_id
group by b.customer_state, year(a.order_purchase_timestamp), month(a.order_purchase_timestamp)
order by b.customer_state, order_year, order_month;

/*Distribution of customers across all states.*/

select customer_state,
count(*) as total_customers
from customers
group by customer_state
order by total_customers desc;

/*Analyze money movement by looking at order prices, freight, and other factors.*/

select round(sum(price),2) as 'total_order_value',
round(sum(freight_value),2) as 'total_freight_value',
round(avg(price),2) as 'average_order_price',
round(avg(freight_value),2) as 'average_freight',
round(max(price),2) as 'highest_order_price',
round(min(price),2) as 'lowest_order_price'
from order_items;

/*Calculate the percentage increase in the cost of orders from 2017 to 2018 (Jan-Aug).*/

WITH yearly_sales AS
(
    SELECT
        YEAR(a.order_purchase_timestamp) AS order_year,
        SUM(b.price) AS sales
    FROM orders AS a
    JOIN order_items AS b
        ON a.order_id = b.order_id
    WHERE MONTH(a.order_purchase_timestamp) BETWEEN 1 AND 8
      AND YEAR(a.order_purchase_timestamp) IN (2017, 2018)
    GROUP BY YEAR(a.order_purchase_timestamp)
)

SELECT
    order_year,
    sales,
    LAG(sales) OVER (ORDER BY order_year) AS previous_year_sales,
    ROUND(
        ((sales - LAG(sales) OVER (ORDER BY order_year))
        / LAG(sales) OVER (ORDER BY order_year)) * 100,
        2
    ) AS percentage_increase
FROM yearly_sales;

/*Calculate the total & average value of order prices and freight for each state.*/

WITH monthly_sales AS
(
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp,'%Y-%m') AS order_month,
        ROUND(SUM(oi.price),2) AS monthly_revenue,
        ROUND(SUM(oi.freight_value),2) AS monthly_freight
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp,'%Y-%m')
)

SELECT
    order_month,
    monthly_revenue,
    monthly_freight,

    -- Running Total
    ROUND(
        SUM(monthly_revenue)
        OVER(
            ORDER BY order_month
        ),
        2
    ) AS running_revenue,

    -- 3-Month Moving Average
    ROUND(
        AVG(monthly_revenue)
        OVER(
            ORDER BY order_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS moving_avg_revenue

FROM monthly_sales
ORDER BY order_month;

/*Calculate the delivery time and the difference between estimated and actual delivery dates.*/

select order_id, order_purchase_timestamp, order_delivered_customer_date, order_estimated_delivery_date, 
DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    ) as 'actual_delivery_days',
DATEDIFF(
        order_delivered_customer_date,
        order_estimated_delivery_date
    ) as 'estimated_vs_actual_days'
from orders;

/*Identify the top 5 states with the highest & lowest average freight values.*/

select a.customer_state, round(avg(c.freight_value),2) as 'average_freight'
from customers as a
join orders as b
on a.customer_id = b.customer_id
join order_items as c
on b.order_id = c.order_id
group by a.customer_state
order by average_freight desc
limit 5;

/*Identify the top 5 states with the highest & lowest average delivery times.*/

/*Highest Delivery Time*/

select a.customer_state,
round(
        avg(
            datediff(
                b.order_delivered_customer_date,
                b.order_purchase_timestamp
            )
        ),2
    ) as average_delivery_days,
'Highest Delivery Time' as 'category'
from customers as a
join orders as b
on a.customer_id = b.customer_id
where b.order_delivered_customer_date is not null
group by a.customer_state
order by average_delivery_days desc
limit 5;

/*Lowest delivery time*/

select a.customer_state,
round(
        avg(
            datediff(
                b.order_delivered_customer_date,
                b.order_purchase_timestamp
            )
        ),2
    ) as average_delivery_days,
'Lowest Delivery Time' as 'category'
from customers as a
join orders as b
on a.customer_id = b.customer_id
where b.order_delivered_customer_date is not null
group by a.customer_state
order by average_delivery_days asc
limit 5;

/*Identify the top 5 states where delivery is faster than the estimated date.*/

select a.customer_state,
round(
        avg(
            datediff(
                b.order_estimated_delivery_date,
                b.order_delivered_customer_date
            )
        ),2
    ) as 'average_early_delivery_days'
from customers as a
join orders as b
on a.customer_id = b.customer_id
where b.order_delivered_customer_date is not null
group by a.customer_state
having average_early_delivery_days > 0
order by average_early_delivery_days desc
limit 5;

/*Month-on-month number of orders placed using different payment types.*/

select year(a.order_purchase_timestamp) as order_year,
month(a.order_purchase_timestamp) as order_month,
b.payment_type,
count(distinct a.order_id) as total_orders
from orders as a
join payments as b
on a.order_id = b.order_id
group by year(a.order_purchase_timestamp), month(a.order_purchase_timestamp), b.payment_type
order by order_year, order_month, b.payment_type;

/*Number of orders based on payment installments.*/

select payment_installments, count(distinct order_id) as 'total_orders'
from payments
group by payment_installments
order by payment_installments;

/*Provide insights and recommendations based on the analysis.*/

Insights

-Orders grew significantly from 2017 to 2018, reflecting strong platform growth.
-Order volume shows clear monthly seasonality, likely tied to seasonal/festival demand.
-Most orders are placed in the afternoon and night, indicating peak customer activity windows.
-A small number of states account for the majority of customers and revenue — order volume is geographically concentrated.
-Freight costs and delivery times vary significantly by state, pointing to regional logistics inefficiencies.
-Some states consistently receive orders earlier than estimated, suggesting strong logistics performance that could be a benchmark for others.
-Credit card payments and installment (EMI) plans are the dominant payment preference among customers.

Recommendations

-Improve logistics and warehouse distribution in slow-delivery states.
-Reduce freight costs using regional fulfillment centers.
-Run marketing campaigns during peak seasons and peak ordering hours.
-Expand business focus in underperforming states.
-Offer better EMI and cashback options to increase customer purchases.
-Use fast-delivery states as benchmarks to improve overall delivery performance.
