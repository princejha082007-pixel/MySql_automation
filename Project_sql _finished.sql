use olist;
-- 1 checking  data quality  
select 'customers' as table_name,
count(*) as total_rows,
sum(case when customer_id is null then 1 else 0 end) as total_null_row
from customers
UNION ALL
SELECT 
    'orders',
    COUNT(*),
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)
FROM orders;

-- 2 Remove invalid orders
create table clean_orders as
select * from orders
where order_status not in ('canceled', 'unavailable');

SELECT * 
FROM clean_orders
WHERE EXISTS (
    SELECT 1 
    FROM clean_orders
    WHERE order_status IN ('canceled', 'unavailable')
);

-- 3 Customer Lifetime 

CREATE TABLE customer_lifetime_value AS
SELECT 
  c.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    SUM(oi.price + oi.freight_value) AS total_spent,
    AVG(oi.price) AS avg_order_value,
    MIN(o.order_purchase_timestamp) AS first_purchase,
    MAX(o.order_purchase_timestamp) AS last_purchase,
    DATEDIFF(MAX(o.order_purchase_timestamp), MIN(o.order_purchase_timestamp)) AS customer_lifetime_days
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_id, c.customer_unique_id, c.customer_city, c.customer_state;

-- 4 product performance table 
CREATE TABLE if not exists product_performance AS
SELECT 
    p.product_id,
    p.product_category_name,
    COUNT(oi.order_item_id) AS total_sold,
    SUM(oi.price) AS total_revenue,
    AVG(oi.price) AS avg_price,
    COUNT(DISTINCT o.customer_id) AS unique_buyers
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_id, p.product_category_name;


-- Business Analysis

--  1 Top 10 Customers by Lifetime Value
select  customer_unique_id,
    customer_city,
    customer_state,
    total_orders,
    total_spent,
    avg_order_value,
   customer_lifetime_days,
    row_number() over(order by total_spent desc)as  customer_rank
    from customer_lifetime_value
    limit 10;
    

--  2 Best Selling Product Categories
SELECT 
    product_category_name,
    total_sold,
    total_revenue,
    ROUND(total_revenue / total_sold, 2) AS avg_price_per_unit,
    RANK() OVER (ORDER BY total_revenue DESC) AS category_rank
FROM product_performance
ORDER BY total_revenue DESC
LIMIT 10;

-- 3 Monthly Sales Trend
select 
date_format(order_purchase_timestamp,"%Y-%m") as month,
count(distinct(o.customer_id)) as unique_customer,
round(sum(oi.price+oi.freight_value),2) as revenue,
count(distinct(o.order_id)) as total_unique_order,
round(avg(oi.price + oi.freight_value),2) AS avg_revenue
from clean_orders o
inner join order_items oi on oi.order_id=o.order_id
group by month;

--  4 Customer Segmentation 
WITH rfm AS (
    SELECT 
        customer_unique_id,
        DATEDIFF('2018-09-30', MAX(order_purchase_timestamp)) AS recency,
        COUNT(o.order_id) AS frequency,
        SUM(oi.price + oi.freight_value) AS monetary
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN customers c ON o.customer_id = c.customer_id
    WHERE order_status = 'delivered'
    GROUP BY customer_unique_id
),
rfm_scores AS (
    SELECT 
        customer_unique_id,
        NTILE(4) OVER (ORDER BY recency) AS recency_score,
        NTILE(4) OVER (ORDER BY frequency) AS frequency_score,
        NTILE(4) OVER (ORDER BY monetary) AS monetary_score
    FROM rfm
)
SELECT 
    customer_unique_id,
    recency_score,
    frequency_score,
    monetary_score,
    CONCAT(recency_score, frequency_score, monetary_score) AS rfm_score,
    CASE 
        WHEN recency_score = 4 AND frequency_score >= 3 THEN 'Champions'
        WHEN recency_score >= 3 AND frequency_score >= 2 THEN 'Loyal Customers'
        WHEN recency_score >= 2 AND frequency_score >= 1 THEN 'At Risk'
        ELSE 'Lost Customers'
    END AS customer_segment
FROM rfm_scores;

-- 5 Payment Method Analysis
SELECT 
    payment_type,
    COUNT(order_id) AS transaction_count,
    SUM(payment_value) AS total_value,
    AVG(payment_value) AS avg_payment,
    COUNT(DISTINCT order_id) AS unique_orders
FROM payments
GROUP BY payment_type
ORDER BY total_value DESC;

-- 6 Customer Retention Required

SELECT
    rfm_segment,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM rfm_analysis),
        2
    ) AS customer_percentage,

    ROUND(SUM(monetary), 2) AS total_revenue,

    ROUND(
        SUM(monetary) * 100.0 /
        (SELECT SUM(monetary) FROM rfm_analysis),
        2
    ) AS revenue_percentage,

    ROUND(AVG(monetary), 2) AS avg_customer_spending

FROM rfm_analysis

GROUP BY rfm_segment

ORDER BY total_customers DESC;


