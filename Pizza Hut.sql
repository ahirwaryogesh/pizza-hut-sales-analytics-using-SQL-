create table order_details(
order_details_id int not null,
order_id int not null,
pizza_id text not null, 
quantity int not null,
primary key (order_details_id));
select * from order_details;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order_details.csv'
INTO TABLE order_details
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 1 Retrieve the total number of orders placed.
select count(order_id) as Totalorders from orders;


-- 2 Calculate the total revenue generated from pizza sales.

SELECT 
    SUM(Pizzas.Price * Order_details.Quantity) AS Total_Revenue
FROM
    order_details
        INNER JOIN
    pizzas ON order_details.pizza_id = pizzas.pizza_id;
    
-- 3 Identify the highest-priced pizza.
select * from pizzas;
select pizza_types.name as Pizza_Name, Pizzas.Price as Price from pizza_types inner join pizzas
on pizza_types.pizza_type_id = Pizzas.pizza_type_id order by price desc Limit 1; 

-- 4 Identify the most common pizza size ordered.
select * from pizza_types;
select * from order_details;
select * from Pizzas;
SELECT 
    Pizzas.size, COUNT(order_deTails.order_details_id)
FROM
    pizzas
        INNER JOIN
    order_details ON order_details.pizza_id = Pizzas.pizza_id
GROUP BY pizzas.size
ORDER BY COUNT(order_deTails.order_details_id) DESC
LIMIT 1;

-- 5 List the top 5 most ordered pizza types along with their quantities.
select * from order_details;
select * from pizza_types;
select * from pizzas;
SELECT 
    pizza_types.name, SUM(order_details.quantity)
FROM
    pizza_types
        INNER JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        INNER JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizza_types.name
ORDER BY SUM(order_details.quantity) DESC
LIMIT 5;

-- 6 Join the necessary tables to find the total quantity of each pizza category ordered.
select * from order_details;
select * from pizza_types;
select * from pizzas;
select pizza_types.category, sum(order_details.quantity) as quantity from order_details inner join pizzas 
on order_details.pizza_id = pizzas.pizza_id inner join	pizza_types on pizza_types.pizza_type_id = pizzas.pizza_type_id 
group by pizza_types.category order by quantity desc;

-- 7 Determine the distribution of orders by hour of the day.
select * from orders;
select hour(order_time), count(order_id) from orders group by hour(order_time) order by hour(order_time)asc;

-- 8 Join relevant tables to find the category-wise distribution of pizzas.
select * from pizza_types;
select category, count(name) from pizza_types group by category;
select category, count(category) from pizza_types group by category;

-- 9 Group the orders by date and calculate the average number of pizzas ordered per day.
select * from orders;
select * from order_details;
select avg(quantity) from
(SELECT 
    orders.order_date, SUM(order_details.quantity) as quantity
FROM
    orders
        INNER JOIN
    order_details ON orders.order_id = order_details.order_id
GROUP BY orders.order_date) as order_quantity;

-- 10 Determine the top 3 most ordered pizza types based on revenue.
select * from pizza_types;
select * from order_details;
select * from pizzas;
select pizza_types.name, sum(order_details.quantity * pizzas.price) as revenue, count(order_details.quantity) as quantity
from order_details inner join pizzas on order_details.pizza_id = pizzas.pizza_id inner join pizza_types 
on pizza_types.pizza_type_id = pizzas.pizza_type_id group by pizza_types.name order by revenue desc;


-- 11 Calculate the percentage contribution of each pizza type to total revenue.
select * from pizza_types;
select * from pizzas;
select * from order_details;
select pizza_types.category, (sum(order_details.quantity * pizzas.price) / 
(select round(sum(order_details.quantity * pizzas.price),2)
as total_sales from order_details inner join pizzas on pizzas.pizza_id = order_details.pizza_id)) * 100  as revenue from pizza_types inner join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id inner join order_details on order_details.pizza_id = pizzas.pizza_id
group by pizza_types.category order by revenue desc;


-- 12 Analyze the cumulative revenue generated over time.
select * from orders;
select * from pizzas;
select * from order_details;
select order_date, sum(revenue) over(order by order_date) as cum_revenue from 
(select orders.order_date, sum(order_details.quantity * pizzas.price) as revenue from orders inner join order_details
on orders.order_id = order_details.order_id inner join pizzas on pizzas.pizza_id = order_details.pizza_id
group by orders.order_date) as sales;

-- 13 Determine the top 3 most ordered pizza types based on revenue for each pizza category
select * from order_details;
select * from orders;
select * from pizzas;
select * from pizza_types;
select name, revenue from 
(select category, name, revenue,
rank() over(partition by category order by revenue desc) as rn
from (select pizza_types.category, pizza_types.name, sum(order_details.quantity * pizzas.price) as revenue from
pizza_types inner join pizzas on pizza_types.pizza_type_id = pizzas.pizza_type_id inner join order_details
on order_details.pizza_id = pizzas.pizza_id group by pizza_types.category, pizza_types.name) as a)as b
where rn <=3;    



