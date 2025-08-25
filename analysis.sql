--Total customers in the database
SELECT COUNT(*) FROM customers;

--Show all product categories available.
SELECT DISTINCT product_category_name FROM products;

--List distinct order statuses.
SELECT DISTINCT order_status FROM orders;

--TOTAL CUSTOMERS AND REPEAT CUSTOMERS
-- Total customers
SELECT COUNT(DISTINCT customer_id) AS Total_Customers
FROM Orders;

-- Repeat buyers
SELECT COUNT(*) AS Repeat_Buyers
FROM (
    SELECT customer_id
    FROM orders
    GROUP BY customer_id
    HAVING COUNT(order_id) > 1
) AS RepeatCustomers;

--Which states (customer_state) have the highest number of customers and how many?
--assuming single state has highest number of customers
SELECT customer_state, count(*) as TOTAL_CUSTOMERS 
FROM CUSTOMERS GROUP BY customer_state
ORDER BY TOTAL_CUSTOMERS DESC LIMIT 1;

--assuming multiple sates have highest number of customers
SELECT customer_state, TOTAL_CUSTOMERS
FROM (
    SELECT customer_state,
           COUNT(*) AS TOTAL_CUSTOMERS,
           RANK() OVER (ORDER BY COUNT(*) DESC) AS rank_num
    FROM customers
    GROUP BY customer_state
) AS ranked
WHERE rank_num = 1;

--What is the average number of items per order?
SELECT AVG(ItemCount) AS Avg_Items_Per_Order
FROM (
    SELECT order_id, COUNT(*) AS ItemCount
    FROM order_items
    GROUP BY order_id
) AS OrderItemCounts;

--Which sellers have the highest total revenue?
WITH seller_revenue AS (
    SELECT seller_id,
           ROUND(SUM(price), 2) AS Total_Revenue
    FROM order_items
    GROUP BY seller_id
)
SELECT seller_id, Total_Revenue
FROM seller_revenue
ORDER BY Total_Revenue DESC;

--What are the top 10 product categories by sales revenue?
SELECT product_category_name, total_revenue_per_category, category_rank
FROM (
    SELECT p.product_category_name,
           SUM(oi.price) AS total_revenue_per_category,
           DENSE_RANK() OVER (ORDER BY SUM(oi.price) DESC) AS category_rank
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.product_category_name
) AS ranked_categories
WHERE category_rank <= 10;


--What percentage of orders are delivered late compared to order_estimated_delivery_date
SELECT ROUND(SUM(CASE WHEN order_delivered_customer_date>order_estimated_delivery_date THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Late_Delivery_Percentage
FROM orders;

--What is the average delivery time per state?

SELECT 
    c.customer_state,
    ROUND(AVG(JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_purchase_timestamp)), 2) AS avg_delivery_days
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days;

--Which sellers have the best on-time delivery performance?
SELECT oi.seller_id, ROUND(SUM(CASE WHEN o.order_delivered_customer_date<=o.order_estimated_delivery_date THEN 1 ELSE 0 END) * 100.0 / COUNT(*),2) AS On_Time_Delivery_Percentage
FROM order_items oi JOIN orders o ON oi.order_id=o.order_id
GROUP BY oi.seller_id
ORDER BY On_Time_Delivery_Percentage DESC;


--How many orders are canceled, and what’s their share of total orders?
SELECT COUNT(*) AS Cancelled_Orders, ROUND(COUNT(*) * 100.0/ (SELECT COUNT(*) FROM orders),2) AS TOTAL_Cancelled_Percentage
FROM orders where order_status='canceled';

--Are certain product categories more prone to late deliveries?
SELECT 
    p.product_category_name,
    ROUND(SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Late_Delivery_Percentage
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY p.product_category_name
ORDER BY Late_Delivery_Percentage DESC;




--What are the most common payment types (credit card, boleto, etc.)?
SELECT payment_type, COUNT(*) AS Total_Payments
FROM order_payments 
GROUP BY payment_type
ORDER BY Total_Payments DESC;

--What is the average number of installments per order?
SELECT AVG(payment_installments) AS Avg_installments_Per_Order
FROM order_payments 
WHERE payment_installments IS NOT NULL;

--Which payment type generates the highest total payment value?
SELECT payment_type, ROUND(SUM(payment_value),2) AS Total_Payment_Value
FROM order_payments
GROUP BY payment_type
ORDER BY Total_Payment_Value DESC;

--Do higher installment counts correlate with higher order values?
SELECT payment_installments, ROUND(AVG(payment_value),2) AS AVG_ORDER_VALUE
FROM order_payments
GROUP BY payment_installments
ORDER BY payment_installments DESC;

--How does payment behavior differ across states?
SELECT c.customer_state, COUNT(DISTINCT o.order_id) AS Total_Orders,
ROUND(SUM(op.payment_value),2) AS Total_Payment_Value,
ROUND(AVG(op.payment_installments),2) AS Avg_installments_Per_Order
FROM customers c JOIN orders o ON c.customer_id=o.customer_id
JOIN order_payments op ON o.order_id=op.order_id
GROUP BY c.customer_state
ORDER BY Total_Orders DESC;


--What is the average review score across all orders?
SELECT ROUND(AVG(review_score),2) AS Avg_Score
FROM order_reviews;



--Which product categories have the lowest review scores?
SELECT p.product_category_name, ROUND(AVG(orr.review_score),2) AS Avg_Review_Score
FROM order_reviews orr JOIN order_items oi ON orr.order_id=oi.order_id
JOIN products p on oi.product_id=p.product_id
GROUP BY p.product_category_name
ORDER BY Avg_Review_Score;

--Do late deliveries correlate with lower review scores?
SELECT CASE WHEN o.order_delivered_customer_date >o.order_estimated_delivery_date THEN 'LATE' ELSE 'ON_TIME' END AS Delivery_status,
ROUND(AVG(orr.review_score),2) AS Avg_Review_Score
FROM order_reviews orr JOIN orders o ON orr.order_id=o.order_id
GROUP BY Delivery_status;


--Which sellers consistently get high review scores?
SELECT oi.seller_id, ROUND(AVG(orr.review_score),2) AS Avg_Review_Score
FROM order_reviews orr JOIN order_items oi ON orr.order_id=oi.order_id
GROUP BY oi.seller_id
ORDER BY Avg_Review_Score DESC;

--How do review scores vary by state?
SELECT c.customer_state, ROUND(AVG(orr.review_score),2) AS Avg_review_score
FROM order_reviews orr JOIN orders o ON orr.order_id=o.order_id
JOIN customers c ON o.customer_id=c.customer_id
GROUP BY c.customer_state
ORDER BY Avg_review_score DESC;


--Which business segment has the highest conversion rate?
SELECT business_segment, 
ROUND(SUM(CASE WHEN order_status='delivered' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),2) AS Conversion_Rate
FROM orders JOIN order_items ON orders.order_id=order_items.order_id
LEFT JOIN leads_closed ON order_items.seller_id=leads_closed.seller_id
GROUP BY business_segment
ORDER BY Conversion_Rate DESC;


--find the top 5 customers who spent the most in total (sum of item prices across all their orders).

WITH customer_spending AS (
    SELECT 
        o.customer_id,
        SUM(oi.price + oi.freight_value) AS total_spent
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.customer_id
)
SELECT 
    customer_id, 
    total_spent
FROM customer_spending
ORDER BY total_spent DESC
LIMIT 5;

--Find the total number of orders placed by each customer, but display it alongside each order.
SELECT 
    customer_id,
    order_id,
    COUNT(order_id) OVER (PARTITION BY customer_id) AS total_orders_by_customer
FROM orders
ORDER BY total_orders_by_customer DESC;

--Rank sellers by their revenue within each state.
SELECT c.customer_state, oi.seller_id, SUM(oi.price) AS revenue,
    RANK() OVER (PARTITION BY c.customer_state ORDER BY SUM(oi.price) DESC) AS state_rank
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_state, oi.seller_id;

