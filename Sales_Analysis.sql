CREATE DATABASE sales_project;
USE sales_project;

SHOW TABLES;

SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM order_items;
SELECT * FROM payments;
SELECT * FROM products;

-- 1. Find customers who have placed more than 3 orders

SELECT o.customer_id,c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM orders AS o
JOIN customers AS c
    ON o.customer_id = c.customer_id
GROUP BY o.customer_id,c.customer_name
HAVING total_orders > 3;


-- 2. Display the Top 5 Customers Based on Total Purchase Value

SELECT c.customer_id,c.customer_name,
    SUM((p.price * oi.quantity) - (p.price * oi.quantity * oi.discount / 100)) AS total_purchase
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
JOIN order_items AS oi
    ON o.order_id = oi.order_id
JOIN products AS p
    ON oi.product_id = p.product_id
GROUP BY c.customer_id,c.customer_name
ORDER BY total_purchase DESC
LIMIT 5;


-- 3. List Products That Have Never Been Ordered

SELECT p.product_id,p.product_name
FROM products AS p
LEFT JOIN order_items AS oi
    ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

-- 4. Find the Most Sold Product (By Quantity)

SELECT p.product_id,p.product_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM products AS p
JOIN order_items AS oi
    ON p.product_id = oi.product_id
GROUP BY p.product_id,p.product_name
ORDER BY total_quantity_sold DESC
LIMIT 1;


-- 5. Show Each Customer's Latest Order

SELECT c.customer_id,c.customer_name,o.order_id,o.order_date
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE o.order_date =
(
    SELECT MAX(o2.order_date)
    FROM orders AS o2
    WHERE o2.customer_id = c.customer_id
)
ORDER BY c.customer_id;


-- 6. Identify Orders Where Payment Failed but Order Status is Delivered

SELECT o.order_id,o.order_status,p.payment_status
FROM orders AS o
JOIN payments AS p
    ON o.order_id = p.order_id
WHERE o.order_status = 'Delivered'
AND p.payment_status = 'Failed';


-- 7. Calculate Total Revenue Generated Per Product Category

SELECT p.category,
    SUM((p.price * oi.quantity) - (p.price * oi.quantity * oi.discount / 100)) AS revenue
FROM products AS p
JOIN order_items AS oi
    ON p.product_id = oi.product_id
GROUP BY p.category;


-- 8. Find Customers Who Placed Orders but Never Made a Successful Payment

SELECT DISTINCT c.customer_id,c.customer_name
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE c.customer_id NOT IN
(
    SELECT o.customer_id
    FROM orders AS o
    JOIN payments AS p
        ON o.order_id = p.order_id
    WHERE p.payment_status = 'Successful'
);


-- 9. Display Each Order Along With the Total Bill Amount After Discount

SELECT oi.order_id,
    SUM((p.price * oi.quantity) - (p.price * oi.quantity * oi.discount / 100)) AS final_bill_amount
FROM order_items AS oi
JOIN products AS p
    ON oi.product_id = p.product_id
GROUP BY oi.order_id
ORDER BY oi.order_id;


-- 10. Find the Second Highest Priced Product in Each Category

SELECT product_id,product_name,category,price
FROM
(
  SELECT prod.product_id,prod.product_name,prod.category,prod.price,
        DENSE_RANK() OVER (PARTITION BY prod.category ORDER BY prod.price DESC) AS price_rank
    FROM products AS prod
) AS ranked_products
WHERE price_rank = 2;


-- 11. Show Month-wise Total Number of Orders and Revenue

SELECT
    DATE_FORMAT(o.order_date,'%Y-%m') AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM((p.price * oi.quantity) - (p.price * oi.quantity * oi.discount / 100)) AS monthly_revenue
FROM orders AS o
JOIN order_items AS oi
    ON o.order_id = oi.order_id
JOIN products AS p
    ON oi.product_id = p.product_id
GROUP BY order_month
ORDER BY order_month;


-- 12. Identify Customers Who Placed an Order on the Same Day They Signed Up

SELECT c.customer_id,c.customer_name,c.signup_date,o.order_date
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
WHERE c.signup_date = o.order_date;

-- 13. Find Products That Were Ordered More Than 10 Times

SELECT p.product_id,p.product_name,
    COUNT(oi.order_id) AS total_orders
FROM products AS p
JOIN order_items AS oi
    ON p.product_id = oi.product_id
GROUP BY
    p.product_id,
    p.product_name
HAVING total_orders > 5;


-- 14. Find the total quantity sold for each category

SELECT p.category,
    SUM(oi.quantity) AS total_quantity
FROM products AS p
JOIN order_items AS oi
    ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_quantity DESC;


-- 15. Find the Average Order Value for Each Customer

SELECT c.customer_id,c.customer_name,
    ROUND(AVG((p.price * oi.quantity) - (p.price * oi.quantity * oi.discount / 100)),2) AS average_order_value
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
JOIN order_items AS oi
    ON o.order_id = oi.order_id
JOIN products AS p
    ON oi.product_id = p.product_id
GROUP BY c.customer_id,c.customer_name
ORDER BY average_order_value DESC;