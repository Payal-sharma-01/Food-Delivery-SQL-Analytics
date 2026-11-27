#questons

#Customer Analysis 

#1. Find the total number of registered customers. 
SELECT COUNT(*) AS total_customers
FROM Customers;

#2. Find the number of customers from each location. 
SELECT l.location_name,
       COUNT(c.customer_id) AS total_customers
FROM Locations l
JOIN Customers c
ON l.location_id = c.location_id
GROUP BY l.location_name;

#3. Find the top 10 customers based on total spending. 
SELECT c.customer_name,
       SUM(p.amount) AS total_spending
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
JOIN Payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Successful'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spending DESC
LIMIT 10;

#4. Find customers who have placed more than 5 orders.
SELECT c.customer_name,
       COUNT(o.order_id) AS total_orders
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 5;

#5. Find customers who have never placed an order. 
SELECT c.customer_name
FROM Customers c
LEFT JOIN Orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

#6. Calculate the average order value for each customer. 
SELECT c.customer_name,
       AVG(p.amount) AS average_order_value
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
JOIN Payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Successful'
GROUP BY c.customer_id, c.customer_name;

#7. Find the customer who has spent the most money. 
SELECT c.customer_name,
       SUM(p.amount) AS total_spending
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
JOIN Payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Successful'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spending DESC
LIMIT 1;

#8. Find customers who placed their first order in 2026. 
SELECT c.customer_name,
       MIN(o.order_date) AS first_order_date
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.customer_name
HAVING YEAR(MIN(o.order_date)) = 2026;

#9. Find the top 5 customers based on completed orders.
SELECT c.customer_name,
       COUNT(o.order_id) AS completed_orders
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
WHERE o.order_status = 'Completed'
GROUP BY c.customer_id, c.customer_name
ORDER BY completed_orders DESC
LIMIT 5;
 
#10. Find customers whose total spending is higher than the average customer spending.
SELECT c.customer_name,
       SUM(p.amount) AS total_spending
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
JOIN Payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Successful'
GROUP BY c.customer_id, c.customer_name
HAVING SUM(p.amount) > (
    SELECT AVG(total_spending)
    FROM (
        SELECT SUM(p2.amount) AS total_spending
        FROM Orders o2
        JOIN Payments p2
        ON o2.order_id = p2.order_id
        WHERE p2.payment_status = 'Successful'
        GROUP BY o2.customer_id
    ) AS customer_spending
);

#Restaurant Analysis 

#11. Find the total number of restaurants.
SELECT COUNT(*) AS total_restaurants
FROM Restaurants;

#12. Find the number of restaurants in each location. 
SELECT l.location_name,
       COUNT(r.restaurant_id) AS total_restaurants
FROM Locations l
JOIN Restaurants r
ON l.location_id = r.location_id
GROUP BY l.location_name;

#13. Find the top 10 restaurants based on total revenue. 
SELECT r.restaurant_name,
       SUM(p.amount) AS total_revenue
FROM Restaurants r
JOIN Orders o
ON r.restaurant_id = o.restaurant_id
JOIN Payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Successful'
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY total_revenue DESC
LIMIT 10;

#14. Find the restaurant that received the highest number of orders. 
SELECT r.restaurant_name,
       COUNT(o.order_id) AS total_orders
FROM Restaurants r
JOIN Orders o
ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY total_orders DESC
LIMIT 1;

#15. Find restaurants having an average rating above 4.5. 
SELECT r.restaurant_name,
       AVG(rv.rating) AS average_rating
FROM Restaurants r
JOIN Reviews rv
ON r.restaurant_id = rv.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name
HAVING AVG(rv.rating) > 4.5;

#16. Find restaurants that have never received an order. 
SELECT r.restaurant_name
FROM Restaurants r
LEFT JOIN Orders o
ON r.restaurant_id = o.restaurant_id
WHERE o.order_id IS NULL;

#17. Find the best-selling food item for each restaurant. 
SELECT restaurant_name, food_name, total_quantity_sold
FROM (
    SELECT r.restaurant_name,
           f.food_name,
           SUM(od.quantity) AS total_quantity_sold,
           RANK() OVER (
               PARTITION BY r.restaurant_id
               ORDER BY SUM(od.quantity) DESC
           ) AS ranking
    FROM Restaurants r
    JOIN Food_Items f
    ON r.restaurant_id = f.restaurant_id
    JOIN Order_Details od
    ON f.food_item_id = od.food_item_id
    GROUP BY r.restaurant_id, r.restaurant_name,
             f.food_item_id, f.food_name
) AS x
WHERE ranking = 1;

#18. Find the restaurant with the highest average order value.
SELECT r.restaurant_name,
       AVG(p.amount) AS average_order_value
FROM Restaurants r
JOIN Orders o
ON r.restaurant_id = o.restaurant_id
JOIN Payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Successful'
AND o.order_status = 'Completed'
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY average_order_value DESC
LIMIT 1;

#19. Find the top 5 restaurants based on average customer rating. 
SELECT r.restaurant_name,
       AVG(rv.rating) AS average_rating
FROM Restaurants r
JOIN Reviews rv
ON r.restaurant_id = rv.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY average_rating DESC
LIMIT 5;

#20. Find restaurants whose revenue is higher than the average restaurant revenue.
SELECT r.restaurant_name,
       SUM(p.amount) AS total_revenue
FROM Restaurants r
JOIN Orders o
ON r.restaurant_id = o.restaurant_id
JOIN Payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Successful'
GROUP BY r.restaurant_id, r.restaurant_name
HAVING SUM(p.amount) > (
    SELECT AVG(total_revenue)
    FROM (
        SELECT SUM(p2.amount) AS total_revenue
        FROM Orders o2
        JOIN Payments p2
        ON o2.order_id = p2.order_id
        WHERE p2.payment_status = 'Successful'
        GROUP BY o2.restaurant_id
    ) AS restaurant_revenue
);

#Food Item Analysis
 
#21. Find the top 10 most ordered food items. 
SELECT f.food_name,
       SUM(od.quantity) AS total_quantity
FROM Food_Items f
JOIN Order_Details od
ON f.food_item_id = od.food_item_id
GROUP BY f.food_item_id, f.food_name
ORDER BY total_quantity DESC
LIMIT 10;

#22. Find the food item generating the highest revenue. 
SELECT f.food_name,
       SUM(od.quantity * od.price) AS total_revenue
FROM Food_Items f
JOIN Order_Details od
ON f.food_item_id = od.food_item_id
GROUP BY f.food_item_id, f.food_name
ORDER BY total_revenue DESC
LIMIT 1;

#23. Find the least ordered food items. 
SELECT f.food_name,
       COALESCE(SUM(od.quantity), 0) AS total_quantity
FROM Food_Items f
LEFT JOIN Order_Details od
ON f.food_item_id = od.food_item_id
GROUP BY f.food_item_id, f.food_name
ORDER BY total_quantity ASC;

#24. Find the average food price for each restaurant. 
SELECT r.restaurant_name,
       AVG(f.price) AS average_food_price
FROM Restaurants r
JOIN Food_Items f
ON r.restaurant_id = f.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name;

#25. Find the most expensive food item in each restaurant. 
SELECT r.restaurant_name,
       f.food_name,
       f.price
FROM Restaurants r
JOIN Food_Items f
ON r.restaurant_id = f.restaurant_id
WHERE f.price = (
    SELECT MAX(f2.price)
    FROM Food_Items f2
    WHERE f2.restaurant_id = r.restaurant_id
);

#26. Find food items that have never been ordered. 
SELECT f.food_name
FROM Food_Items f
LEFT JOIN Order_Details od
ON f.food_item_id = od.food_item_id
WHERE od.food_item_id IS NULL;

#27. Find the total quantity sold for each food category. 
SELECT f.category,
       SUM(od.quantity) AS total_quantity_sold
FROM Food_Items f
JOIN Order_Details od
ON f.food_item_id = od.food_item_id
GROUP BY f.category
ORDER BY total_quantity_sold DESC;

#28. Find the food category generating the highest revenue.
SELECT f.category,
       SUM(od.quantity * od.price) AS total_revenue
FROM Food_Items f
JOIN Order_Details od
ON f.food_item_id = od.food_item_id
GROUP BY f.category
ORDER BY total_revenue DESC
LIMIT 1;

#Sales & Revenue Analysis 

#29. Calculate the total number of orders. 
SELECT COUNT(*) AS total_orders
FROM Orders;

#30. Calculate the total revenue generated. 
SELECT SUM(amount) AS total_revenue
FROM Payments
WHERE payment_status = 'Successful';

#31. Calculate the Average Order Value (AOV). 
SELECT SUM(p.amount) / COUNT(DISTINCT o.order_id) AS average_order_value
FROM Orders o
JOIN Payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Successful';

#32. Find monthly revenue for 2026. 
SELECT MONTH(order_date) AS month,
       SUM(p.amount) AS monthly_revenue
FROM Orders o
JOIN Payments p
ON o.order_id = p.order_id
WHERE YEAR(o.order_date) = 2026
AND p.payment_status = 'Successful'
GROUP BY MONTH(order_date)
ORDER BY month;

#33. Find the month with the highest revenue. 
SELECT MONTH(o.order_date) AS month,
       SUM(p.amount) AS total_revenue
FROM Orders o
JOIN Payments p
ON o.order_id = p.order_id
WHERE YEAR(o.order_date) = 2026
AND p.payment_status = 'Successful'
GROUP BY MONTH(o.order_date)
ORDER BY total_revenue DESC
LIMIT 1;

#34. Find the month with the lowest revenue. 
SELECT MONTH(o.order_date) AS month,
       SUM(p.amount) AS total_revenue
FROM Orders o
JOIN Payments p
ON o.order_id = p.order_id
WHERE YEAR(o.order_date) = 2026
AND p.payment_status = 'Successful'
GROUP BY MONTH(o.order_date)
ORDER BY total_revenue ASC
LIMIT 1;

#35. Find the number of completed, cancelled, and pending orders. 
SELECT order_status,
       COUNT(*) AS total_orders
FROM Orders
GROUP BY order_status;

#36. Calculate the order cancellation rate. 
SELECT 
    (SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END)
     / COUNT(*)) * 100 AS cancellation_rate
FROM Orders;

#37. Find the location generating the highest revenue. 
SELECT l.location_name,
       SUM(p.amount) AS total_revenue
FROM Locations l
JOIN Orders o
ON l.location_id = o.delivery_location_id
JOIN Payments p
ON o.order_id = p.order_id
WHERE p.payment_status = 'Successful'
GROUP BY l.location_id, l.location_name
ORDER BY total_revenue DESC
LIMIT 1;

#38. Find the daily revenue for a selected month. 
SELECT DATE(o.order_date) AS order_day,
       SUM(p.amount) AS daily_revenue
FROM Orders o
JOIN Payments p
ON o.order_id = p.order_id
WHERE YEAR(o.order_date) = 2026
AND MONTH(o.order_date) = 8
AND p.payment_status = 'Successful'
GROUP BY DATE(o.order_date)
ORDER BY order_day;

#Delivery Analysis 

#39. Find the total number of delivery partners. 
SELECT COUNT(*) AS total_delivery_partners
FROM Delivery_Partners;

#40. Find the top 10 delivery partners based on completed deliveries. 
SELECT d.partner_name,
       COUNT(o.order_id) AS completed_deliveries
FROM Delivery_Partners d
JOIN Orders o
ON d.delivery_partner_id = o.delivery_partner_id
WHERE o.order_status = 'Completed'
GROUP BY d.delivery_partner_id, d.partner_name
ORDER BY completed_deliveries DESC
LIMIT 10;

#41. Calculate the average delivery time for each delivery partner.
SELECT d.partner_name,
       AVG(o.delivery_time_minutes) AS average_delivery_time
FROM Delivery_Partners d
JOIN Orders o
ON d.delivery_partner_id = o.delivery_partner_id
WHERE o.order_status = 'Completed'
GROUP BY d.delivery_partner_id, d.partner_name;
 
#42. Find the delivery partner with the fastest average delivery time. 
SELECT d.partner_name,
       AVG(o.delivery_time_minutes) AS average_delivery_time
FROM Delivery_Partners d
JOIN Orders o
ON d.delivery_partner_id = o.delivery_partner_id
WHERE o.order_status = 'Completed'
GROUP BY d.delivery_partner_id, d.partner_name
ORDER BY average_delivery_time ASC
LIMIT 1;

#43. Find delivery partners who completed more deliveries than the average delivery partner. 
SELECT d.partner_name,
       COUNT(o.order_id) AS completed_deliveries
FROM Delivery_Partners d
LEFT JOIN Orders o
ON d.delivery_partner_id = o.delivery_partner_id
AND o.order_status = 'Completed'
GROUP BY d.delivery_partner_id, d.partner_name
HAVING COUNT(o.order_id) > (
    SELECT AVG(completed_deliveries)
    FROM (
        SELECT d2.delivery_partner_id,
               COUNT(o2.order_id) AS completed_deliveries
        FROM Delivery_Partners d2
        LEFT JOIN Orders o2
        ON d2.delivery_partner_id = o2.delivery_partner_id
        AND o2.order_status = 'Completed'
        GROUP BY d2.delivery_partner_id
    ) AS delivery_count
);

#44. Find the location with the highest number of delayed deliveries. 
SELECT l.location_name,
       COUNT(o.order_id) AS delayed_deliveries
FROM Locations l
JOIN Orders o
ON l.location_id = o.delivery_location_id
WHERE o.delivery_time_minutes > 40
GROUP BY l.location_id, l.location_name
ORDER BY delayed_deliveries DESC
LIMIT 1;

#Payment Analysis 

#45. Find the most frequently used payment method.
SELECT payment_method,
       COUNT(*) AS total_transactions
FROM Payments
GROUP BY payment_method
ORDER BY total_transactions DESC
LIMIT 1;
 
#46. Calculate total revenue generated through each payment method. 
SELECT payment_method,
       SUM(amount) AS total_revenue
FROM Payments
WHERE payment_status = 'Successful'
GROUP BY payment_method
ORDER BY total_revenue DESC;

#47. Find the number of successful and failed payments. 
SELECT payment_status,
       COUNT(*) AS total_payments
FROM Payments
GROUP BY payment_status;

#48. Find the payment method with the highest transaction failure rate.
SELECT payment_method,
       (SUM(CASE WHEN payment_status = 'Failed' THEN 1 ELSE 0 END)
       / COUNT(*)) * 100 AS failure_rate
FROM Payments
GROUP BY payment_method
ORDER BY failure_rate DESC
LIMIT 1;

#Business Analysis 

#49. Find restaurants with high revenue but low customer ratings. 
SELECT r.restaurant_name,
       revenue_data.total_revenue,
       rating_data.average_rating
FROM Restaurants r
JOIN (
    SELECT o.restaurant_id,
           SUM(p.amount) AS total_revenue
    FROM Orders o
    JOIN Payments p
    ON o.order_id = p.order_id
    WHERE p.payment_status = 'Successful'
    GROUP BY o.restaurant_id
) AS revenue_data
ON r.restaurant_id = revenue_data.restaurant_id
JOIN (
    SELECT restaurant_id,
           AVG(rating) AS average_rating
    FROM Reviews
    GROUP BY restaurant_id
) AS rating_data
ON r.restaurant_id = rating_data.restaurant_id
WHERE revenue_data.total_revenue > (
    SELECT AVG(total_revenue)
    FROM (
        SELECT o2.restaurant_id,
               SUM(p2.amount) AS total_revenue
        FROM Orders o2
        JOIN Payments p2
        ON o2.order_id = p2.order_id
        WHERE p2.payment_status = 'Successful'
        GROUP BY o2.restaurant_id
    ) AS avg_revenue
)
AND rating_data.average_rating < (
    SELECT AVG(rating)
    FROM Reviews
);

#50. Create a SQL View containing Total Orders, Total Revenue, Average Order Value, Completed Orders, Cancelled Orders, Average Rating, and Average Delivery Time.
SELECT * FROM food_delivery.restaurant_analytics;