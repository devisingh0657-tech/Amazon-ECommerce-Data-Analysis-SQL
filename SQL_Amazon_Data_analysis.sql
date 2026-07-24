
use amazon;

-- Q1: Find the total number of orders fulfilled by each seller state.
-- Purpose: To see which state sells the most products so Amazon can build more warehouses there.
    
    select s.Seller_state, count( distinct oi.order_id) as Total_number_of_orders from sellers s
    inner join order_items oi on s.seller_id = oi.seller_id
    group by s.seller_state
    order by Total_number_of_orders;
    
    
-- Q2: For each product category, calculate the cumulative revenue generated as orders come in over time.
-- Purpose: To track how sales money grows over time in each category so teams can plan discount offers.
    
select coalesce(p.Product_category_name, 'Unknown') as Category_name, date(o.order_purchase_timestamp) as Order_date,
round(sum(oi.price) over(
partition by p.product_category_name
order by date(o.order_purchase_timestamp)),2) As Cumulative_revenue
from order_items oi
join orders o on oi.order_id = o.order_id
join products p on oi.product_id = p.product_id
order by p.product_category_name, Order_date;

    
-- Q3: Which payment method do customers use the most, and what is the average order value for each payment type?
-- Purpose: To find out how most people like to pay and which payment method brings in the biggest orders.
  
  select Payment_type, count(distinct order_id) as Total_orders,
  round(avg(payment_value),2) as Avg_order_value
  from order_payments
  group by Payment_type
  order by Total_orders desc;
    
    
-- Q4: Find the customer who has spent the most money across all their orders.
-- Purpose: To identify the top spender on the platform and reward them with VIP benefits.
    
select c.Customer_unique_id, round(sum(op.payment_value),2) as Total_spent
from customers c
join orders o on c.customer_id = o.customer_id
join order_payments op on o.order_id = op.order_id
group by c.customer_unique_id
order by Total_spent desc
limit 1; 
    
    
-- Q5: Find the average review score for each product category.
-- Purpose: To find unhappy product categories so the team can fix product quality or delivery issues.
    
select coalesce( p.product_category_name, 'unknown') as Category_name,
round(avg(r.review_score),2) as Avg_review_score
from order_reviews r
join order_items oi on r.order_id = oi.order_id
join products p on oi.product_id = p.product_id
group by Category_name
order by Avg_review_score desc;
    
    
    
-- Q6: Find the total number of orders placed by each customer, broken down by the state they live in.
-- Purpose: To see where frequent shoppers live and send special offers to areas with low orders.  
    
  select c.Customer_id, c.Customer_state, count(distinct o.order_id) as Total_order_placed
  from customers c
  join orders o on c.customer_id = o.customer_id
  group by c.customer_id, c.customer_state
  order by Total_order_placed desc;
  

    
-- Q7: Identify sellers who registered on the platform but have never fulfilled a single order.
-- Purpose: To find inactive sellers so the team can help them start selling or remove their accounts.
 
 select s.Seller_id from sellers s
 left join order_items oi on s.seller_id = oi.seller_id
 where oi.seller_id is null;
 
 
-- Q8: Find the top 5 product categories by total revenue.
-- Purpose: To find the highest-earning product categories and feature them on the app's home page during sales.
    
select coalesce( p.product_category_name, 'unknown') as Category_name,
round(sum(oi.price),0) as Total_revenue
from order_items oi
join products p on oi.product_id = p.product_id
group by Category_name
order by Total_revenue desc
limit 5;
  
  
  
  
-- Q9: Find the median delivery time (in days) between order placement and actual delivery.
-- Purpose: To calculate the true average delivery time without a few extremely late deliveries ruining the numbers.
  
  with Delivery_time as (
  select datediff(order_delivered_customer_date, order_purchase_timestamp) as Delivery_days,
  row_number() over (order by datediff(order_delivered_customer_date, order_purchase_timestamp)) as Row_num,
  count(*) over () as Total_count
  from orders
  where order_status = 'delivered' and order_delivered_customer_date is not null)
  select round(avg(delivery_days), 1) as Median_delivery_days from Delivery_time
  where Row_num in (floor (Total_count + 1 / 2));                          -- we use here (N + 1) / 2  method to calculate median. 
																		   --  Function 'ciel' also can be use here.
  
  

-- Q10: Find all products that have never been ordered.
-- Purpose: To clean up unsold items that waste search space on the website.
  
 select p.Product_id, p.Product_category_name from products p
  left join order_items oi on p.product_id = oi.product_id
  where oi.product_id is null;
  
  
-- Q11: Find sellers who have fulfilled more orders than the average seller on the platform.
-- Purpose: To find top-performing sellers and reward them with a "Top Seller" badge.
    
     with seller_orders as(
    select seller_id, count( distinct order_id) as Total_orders
    from order_items
    group by seller_id)
    select Seller_id, Total_orders from seller_orders
    where Total_orders > (select avg(Total_orders) from seller_orders)
    order by Total_orders desc;
    
    
-- Q12: Find which Brazilian states have the highest average customer review score for orders delivered there.
-- Purpose: To check delivery quality in each state and push slow delivery partners to improve.
    
  select c.Customer_State, round(avg(r.review_score),2) Avg_review_score, count(distinct o.order_id) as Total_orders from orders o
  join customers c on o.customer_id = c.customer_id
  join order_reviews r on o.order_id = r. order_id
  where  o.order_status = 'delivered'
  group by c.customer_state
  order by Avg_review_score desc;
    
    
-- Q13: Identify customers who have placed orders but never left a review.
-- Purpose: To find regular buyers who don't write reviews and send them review reminder emails.
    
   select o.Customer_id, r.Review_id from orders o
   left join order_reviews r on o.order_id = r.order_id
   where r.review_id is null;
    
    
-- Q14: Find the month with the highest number of orders placed across the entire platform.
-- Purpose: To know the busiest shopping month of the year so Amazon can hire extra delivery staff in advance
    
    select monthname(order_purchase_timestamp) as Order_month,
    count( distinct order_id) as Total_orders from orders
    group by order_month
    order by Total_orders desc
    limit 1;
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    