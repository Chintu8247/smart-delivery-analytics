CREATE TABLE customers (
    customer_id     INT PRIMARY KEY,
    customer_name   VARCHAR(100) NOT NULL,
    age             INT CHECK (age BETWEEN 10 AND 100),
    gender          VARCHAR(10),
    city            VARCHAR(50) NOT NULL,
    signup_date     DATE NOT NULL
);

CREATE TABLE restaurants (
    restaurant_id   INT PRIMARY KEY,
    restaurant_name VARCHAR(100) NOT NULL,
    cuisine_type    VARCHAR(50) NOT NULL,
    city            VARCHAR(50) NOT NULL,
    rating          DECIMAL(2,1) CHECK (rating BETWEEN 0.0 AND 5.0)
);

CREATE TABLE delivery_partners (
    partner_id      INT PRIMARY KEY,
    partner_name    VARCHAR(100) NOT NULL,
    vehicle_type    VARCHAR(20) CHECK (vehicle_type IN ('Bike','Scooter','Bicycle','Electric Bike')),
    joining_date    DATE NOT NULL
);

CREATE TABLE orders (
    order_id        INT PRIMARY KEY,
    customer_id     INT NOT NULL,
    restaurant_id   INT NOT NULL,
    partner_id      INT NOT NULL,
    order_time      timestamp NOT NULL,
    delivered_time  timestamp NULL,                 -- blank if not delivered
    order_amount    DECIMAL(10,2) NOT NULL CHECK (order_amount >= 0),
    delivery_fee    DECIMAL(8,2)  NOT NULL CHECK (delivery_fee >= 0),
    status          VARCHAR(20) NOT NULL CHECK (status IN ('Delivered','Cancelled','Pending')),
    CONSTRAINT fk_orders_customer   FOREIGN KEY (customer_id)   REFERENCES customers(customer_id),
    CONSTRAINT fk_orders_restaurant FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id),
    CONSTRAINT fk_orders_partner    FOREIGN KEY (partner_id)    REFERENCES delivery_partners(partner_id)
);

CREATE TABLE payments (
    payment_id      INT PRIMARY KEY,
    order_id        INT NOT NULL,
    payment_mode    VARCHAR(20) NOT NULL CHECK (
                        payment_mode IN ('UPI','Credit Card','Debit Card','Cash on Delivery','Wallet')
                    ),
    amount          DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE ratings (
    rating_id       INT PRIMARY KEY,
    order_id        INT NOT NULL,
    customer_rating DECIMAL(2,1) CHECK (customer_rating BETWEEN 1.0 AND 5.0),
    feedback        TEXT,
    CONSTRAINT fk_ratings_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
CREATE TABLE customer_behavior (
    customer_id     INT PRIMARY KEY,
    total_orders    INT NOT NULL CHECK (total_orders >= 0),
    total_spending  DECIMAL(12,2) NOT NULL CHECK (total_spending >= 0),
    avg_order_value DECIMAL(10,2) NOT NULL CHECK (avg_order_value >= 0),
    last_order_days INT NOT NULL CHECK (last_order_days >= 0),
    churn_flag      INT NOT NULL CHECK (churn_flag IN (0,1)),
    CONSTRAINT fk_behavior_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

select*from orders;
select*from customers;
select*from restaurants;
select*from payments;
select*from customer_behavior;
select*from delivery_partners;

UPDATE orders
SET delivered_time = '2000-01-01 00:00:00'
WHERE delivered_time IS NULL;


SELECT customer_name,
       age,
       gender,
       city,
       signup_date,
       COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_name, age, gender, city, signup_date
HAVING COUNT(*) > 1;

SELECT *
FROM restaurants
WHERE (restaurant_name, cuisine_type, city, rating) IN
(
    SELECT restaurant_name,
           cuisine_type,
           city,
           rating
    FROM restaurants
    GROUP BY restaurant_name, cuisine_type, city, rating
    HAVING COUNT(*) > 1
);

SELECT *
FROM delivery_partners
WHERE (partner_name, vehicle_type, joining_date) IN (
    SELECT partner_name,
           vehicle_type,
           joining_date
    FROM delivery_partners
    GROUP BY partner_name, vehicle_type, joining_date
    HAVING COUNT(*) > 1
);

SELECT *
FROM orders
WHERE (customer_id,
       restaurant_id,
       partner_id,
       order_time,
       order_amount,
       delivery_fee,
       status) IN
(
    SELECT customer_id,
           restaurant_id,
           partner_id,
           order_time,
           order_amount,
           delivery_fee,
           status
    FROM orders
    GROUP BY customer_id,
             restaurant_id,
             partner_id,
             order_time,
             order_amount,
             delivery_fee,
             status
    HAVING COUNT(*) > 1
);
SELECT *
FROM payments
WHERE (order_id, payment_mode, amount) IN
(
    SELECT order_id,
           payment_mode,
           amount
    FROM payments
    GROUP BY order_id, payment_mode, amount
    HAVING COUNT(*) > 1
);


SELECT order_id,
       customer_rating,
       feedback,
       COUNT(*) AS duplicate_count
FROM ratings
GROUP BY order_id, customer_rating, feedback
HAVING COUNT(*) > 1;

SELECT total_orders,
       total_spending,
       avg_order_value,
       last_order_days,
       churn_flag,
       COUNT(*) AS duplicate_count
FROM customer_behavior
GROUP BY total_orders,
         total_spending,
         avg_order_value,
         last_order_days,
         churn_flag
HAVING COUNT(*) > 1;

UPDATE delivery_partners
SET
    partner_name = TRIM(partner_name),
    vehicle_type = TRIM(vehicle_type);

UPDATE payments
SET
    payment_mode = TRIM(payment_mode);


--Which restaurants are associated with the longest average delivery times?
SELECT
    r.restaurant_id,
    r.restaurant_name,
    r.cuisine_type,
    r.city,
    COUNT(o.order_id)                                                         AS total_delivered_orders,
    ROUND(AVG(EXTRACT(EPOCH FROM (o.delivered_time - o.order_time)) / 60), 2) AS avg_delivery_mins
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
WHERE o.status           = 'Delivered'
  AND o.delivered_time  != '2000-01-01 00:00:00'   
GROUP BY r.restaurant_id, r.restaurant_name, r.cuisine_type, r.city
ORDER BY avg_delivery_mins DESC
LIMIT 10;


---Which delivery partners have the highest average time per order?

SELECT
    dp.partner_id,
    dp.partner_name,
    dp.vehicle_type,
    COUNT(o.order_id)                                                          AS total_delivered_orders,
    ROUND(AVG(EXTRACT(EPOCH FROM (o.delivered_time - o.order_time)) / 60), 2) AS avg_delivery_mins
FROM orders o
JOIN delivery_partners dp ON o.partner_id = dp.partner_id
WHERE o.status          = 'Delivered'
  AND o.delivered_time != '2000-01-01 00:00:00'
GROUP BY dp.partner_id, dp.partner_name, dp.vehicle_type
ORDER BY avg_delivery_mins DESC
LIMIT 10;

--Which cities experience the most delivery delays?
WITH delivery_times AS (
    SELECT
        r.city,
        o.order_id,
        EXTRACT(EPOCH FROM (o.delivered_time - o.order_time)) / 60 AS delivery_mins
    FROM orders o
    JOIN restaurants r ON o.restaurant_id = r.restaurant_id
    WHERE o.status          = 'Delivered'
      AND o.delivered_time != '2000-01-01 00:00:00'
),
platform_avg AS (
    SELECT AVG(delivery_mins) AS avg_mins
    FROM delivery_times
)
SELECT
    dt.city,
    COUNT(dt.order_id)                                     AS total_orders,
    ROUND(AVG(dt.delivery_mins)::NUMERIC, 2)               AS avg_delivery_mins,
    SUM(CASE WHEN dt.delivery_mins > pa.avg_mins
             THEN 1 ELSE 0 END)                            AS delayed_orders,
    ROUND(
        (SUM(CASE WHEN dt.delivery_mins > pa.avg_mins
                  THEN 1 ELSE 0 END) * 100.0 / COUNT(*))
    ::NUMERIC, 2)                                          AS delay_percentage
FROM delivery_times dt
CROSS JOIN platform_avg pa
GROUP BY dt.city
ORDER BY avg_delivery_mins DESC;



--Are delivery delays increasing or decreasing over time?
WITH monthly_delays AS (
    SELECT
        DATE_TRUNC('month', order_time) AS month,
        AVG(
            EXTRACT(EPOCH FROM (delivered_time - order_time)) / 60
        ) AS avg_delivery_time
    FROM orders
    WHERE status = 'Delivered'
      AND delivered_time <> '2000-01-01 00:00:00'
    GROUP BY DATE_TRUNC('month', order_time)
)
SELECT
    month,
    ROUND(avg_delivery_time::numeric, 2) AS avg_delivery_time,
    COALESCE(
        ROUND(
            LAG(avg_delivery_time) OVER (ORDER BY month)::numeric,
            2
        ),
        0
    ) AS previous_month,
    COALESCE(
        ROUND(
            (
                avg_delivery_time -
                LAG(avg_delivery_time) OVER (ORDER BY month)
            )::numeric,
            2
        ),
        0
    ) AS change_in_minutes
FROM monthly_delays
ORDER BY month;

--Restaurants with Highest Average Delivery Time
SELECT
    r.restaurant_name,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (o.delivered_time - o.order_time))/60)::numeric,
        2
    ) AS avg_delivery_time
FROM orders o
JOIN restaurants r
ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'Delivered'
  AND o.delivered_time <> '2000-01-01 00:00:00'
GROUP BY r.restaurant_name
ORDER BY avg_delivery_time DESC
LIMIT 10;

--Delivery Partners Causing Maximum Delays

SELECT
    dp.partner_name,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (o.delivered_time - o.order_time))/60)::numeric,
        2
    ) AS avg_delivery_time
FROM orders o
JOIN delivery_partners dp
ON o.partner_id = dp.partner_id
WHERE o.status = 'Delivered'
  AND o.delivered_time <> '2000-01-01 00:00:00'
GROUP BY dp.partner_name
ORDER BY avg_delivery_time DESC
LIMIT 10;





--Delays vs Customer Ratings
SELECT
    CASE
        WHEN EXTRACT(EPOCH FROM (o.delivered_time - o.order_time))/60 < 40
            THEN 'Fast'
        WHEN EXTRACT(EPOCH FROM (o.delivered_time - o.order_time))/60 BETWEEN 40 AND 60
            THEN 'Normal'
        ELSE 'Slow'
    END AS delivery_speed,
    ROUND(AVG(r.customer_rating)::numeric,2) AS avg_rating
FROM orders o
JOIN ratings r
ON o.order_id = r.order_id
WHERE o.status='Delivered'
GROUP BY delivery_speed;


--Peak Hours with Highest Delays
SELECT
    EXTRACT(HOUR FROM order_time) AS order_hour,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (delivered_time - order_time))/60)::numeric,
        2
    ) AS avg_delivery_time
FROM orders
WHERE status='Delivered'
  AND delivered_time <> '2000-01-01 00:00:00'
GROUP BY order_hour
ORDER BY avg_delivery_time DESC;


--Fastest Delivery Partners
SELECT
    dp.partner_name,
    COUNT(*) AS deliveries,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (o.delivered_time - o.order_time))/60)::numeric,
        2
    ) AS avg_delivery_time
FROM orders o
JOIN delivery_partners dp
ON o.partner_id = dp.partner_id
WHERE o.status='Delivered'
GROUP BY dp.partner_name
HAVING COUNT(*) >= 20
ORDER BY avg_delivery_time ASC
LIMIT 10;


--Which restaurants receive the highest volume of cancellations?

SELECT
    r.restaurant_name,
    COUNT(*) AS cancellation_count
FROM orders o
JOIN restaurants r
    ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'Cancelled'
GROUP BY r.restaurant_name
ORDER BY cancellation_count DESC
LIMIT 10;
--Which cities have the highest cancellation rates by percentage

SELECT
    r.city,
    COUNT(CASE WHEN o.status = 'Cancelled' THEN 1 END) AS cancelled_orders,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(CASE WHEN o.status = 'Cancelled' THEN 1 END) * 100.0
        / COUNT(*),
        2
    ) AS cancellation_rate_percentage
FROM orders o
JOIN restaurants r
    ON o.restaurant_id = r.restaurant_id
GROUP BY r.city
ORDER BY cancellation_rate_percentage DESC;

--Is there a correlation between delivery delays and cancellations
SELECT
    CASE
        WHEN EXTRACT(EPOCH FROM (delivered_time - order_time))/60 < 40
            THEN 'Fast'
        WHEN EXTRACT(EPOCH FROM (delivered_time - order_time))/60 BETWEEN 40 AND 60
            THEN 'Normal'
        ELSE 'Delayed'
    END AS delivery_category,
    COUNT(*) AS orders_count
FROM orders
WHERE status = 'Delivered'
  AND delivered_time <> '2000-01-01 00:00:00'
GROUP BY delivery_category;



WITH restaurant_metrics AS (
    SELECT
        r.restaurant_name,
        COUNT(CASE WHEN o.status='Cancelled' THEN 1 END) AS cancellations,
        ROUND(
            AVG(
                CASE
                    WHEN o.status='Delivered'
                    THEN EXTRACT(EPOCH FROM (o.delivered_time-o.order_time))/60
                END
            )::numeric,
            2
        ) AS avg_delivery_time
    FROM orders o
    JOIN restaurants r
        ON o.restaurant_id=r.restaurant_id
    GROUP BY r.restaurant_name
)
SELECT *
FROM restaurant_metrics
ORDER BY cancellations DESC, avg_delivery_time DESC;


--On which days and at which times do cancellations peak
--By Day of Week
SELECT
    TO_CHAR(order_time,'Day') AS day_name,
    COUNT(*) AS cancellations
FROM orders
WHERE status='Cancelled'
GROUP BY day_name
ORDER BY cancellations DESC
--By Hour of Day

SELECT
    EXTRACT(HOUR FROM order_time) AS order_hour,
    COUNT(*) AS cancellations
FROM orders
WHERE status='Cancelled'
GROUP BY order_hour
ORDER BY cancellations DESC;
--Day + Hour Combination
SELECT
    TO_CHAR(order_time,'Day') AS day_name,
    EXTRACT(HOUR FROM order_time) AS order_hour,
    COUNT(*) AS cancellations
FROM orders
WHERE status='Cancelled'
GROUP BY day_name, order_hour
ORDER BY cancellations DESC
LIMIT 10;



--Revenue Lost Due to Cancellations


SELECT
    ROUND(SUM(order_amount + delivery_fee),2) AS revenue_lost
FROM orders
WHERE status='Cancelled';

--Revenue Loss by Restaurant

SELECT
    r.restaurant_name,
    ROUND(SUM(o.order_amount + o.delivery_fee),2) AS revenue_lost
FROM orders o
JOIN restaurants r
ON o.restaurant_id = r.restaurant_id
WHERE o.status='Cancelled'
GROUP BY r.restaurant_name
ORDER BY revenue_lost DESC;

--Peak Cancellation Hours
SELECT
    EXTRACT(HOUR FROM order_time) AS hour,
    COUNT(*) AS cancellations
FROM orders
WHERE status='Cancelled'
GROUP BY hour
ORDER BY cancellations DESC;


--Peak Cancellation Days

SELECT
    TO_CHAR(order_time,'Day') AS day_name,
    COUNT(*) AS cancellations
FROM orders
WHERE status='Cancelled'
GROUP BY day_name
ORDER BY cancellations DESC;

--Monthly Cancellation Trend
SELECT
    DATE_TRUNC('month', order_time) AS month,
    COUNT(*) AS cancellations
FROM orders
WHERE status='Cancelled'
GROUP BY month
ORDER BY month;

--Which restaurants generate the highest total revenue

SELECT
    r.restaurant_name,
    ROUND(SUM(o.order_amount + o.delivery_fee), 2) AS total_revenue
FROM orders o
JOIN restaurants r
ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'Delivered'
GROUP BY r.restaurant_name
ORDER BY total_revenue DESC
LIMIT 10;
select*from restaurants;
select*from orders;
--Which cities contribute the most to overall company revenue

SELECT
    r.city,
    ROUND(SUM(o.order_amount + o.delivery_fee), 2) AS total_revenue
FROM orders o
JOIN restaurants r
ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'Delivered'
GROUP BY r.city
ORDER BY total_revenue DESC;
--Which payment methods are most popular and most valuable

select*from payments;
SELECT
    p.payment_mode,
    COUNT(*) AS total_transactions
FROM payments p
GROUP BY p.payment_mode
ORDER BY total_transactions DESC;

--Most Valuable Payment Method
SELECT
    p.payment_mode,
    ROUND(SUM(p.amount), 2) AS total_revenue
FROM payments p
GROUP BY p.payment_mode
ORDER BY total_revenue DESC;
--What are the monthly revenue trends over the past year
SELECT
    DATE_TRUNC('month', o.order_time) AS month,
    ROUND(
        SUM(o.order_amount + o.delivery_fee),
        2
    ) AS monthly_revenue
FROM orders o
WHERE o.status = 'Delivered'
GROUP BY month
ORDER BY month;

--Month-over-Month Growth
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_time) AS month,
        SUM(order_amount + delivery_fee) AS revenue
    FROM orders
    WHERE status = 'Delivered'
    GROUP BY month
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        LAG(revenue) OVER (ORDER BY month),
        2
    ) AS previous_month_revenue,
    ROUND(
        revenue -
        LAG(revenue) OVER (ORDER BY month),
        2
    ) AS revenue_change
FROM monthly_revenue
ORDER BY month;



--Revenue by Cuisine Type

SELECT
    r.cuisine_type,
    ROUND(SUM(o.order_amount + o.delivery_fee),2) AS revenue
FROM orders o
JOIN restaurants r
ON o.restaurant_id=r.restaurant_id
WHERE o.status='Delivered'
GROUP BY r.cuisine_type
ORDER BY revenue DESC;
--Who are the Top 10 Most Valuable Customers by Lifetime Spending
SELECT
    c.customer_id,
    c.customer_name,
    ROUND(SUM(o.order_amount + o.delivery_fee), 2) AS lifetime_spending
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.customer_name
ORDER BY lifetime_spending DESC
LIMIT 10;

--Which Customers Order Most Frequently, and What is Their Average Order Value
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders,
    ROUND(AVG(o.order_amount + o.delivery_fee), 2) AS avg_order_value
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_orders DESC;

--Which Customers Have Gone Inactive in the Last 90 Days
SELECT
    c.customer_id,
    c.customer_name,
    cb.last_order_days
FROM customers c
JOIN customer_behavior cb
ON c.customer_id = cb.customer_id
WHERE cb.last_order_days > 90
ORDER BY cb.last_order_days DESC;

select*from customer_behavior;

--What Behavioural Patterns Signal That a Customer is About to Churn
--Churn Risk Segmentation
SELECT
    customer_id,
    total_orders,
    total_spending,
    avg_order_value,
    last_order_days,
    churn_flag,
    CASE
        WHEN last_order_days > 90 THEN 'High Risk'
        WHEN last_order_days BETWEEN 60 AND 90 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS churn_risk
FROM customer_behavior
ORDER BY last_order_days DESC;


--Identify High-Spending Customers at Risk
SELECT
    c.customer_name,
    cb.total_spending,
    cb.total_orders,
    cb.last_order_days
FROM customer_behavior cb
JOIN customers c
ON cb.customer_id = c.customer_id
WHERE cb.last_order_days > 90
  AND cb.total_spending > (
      SELECT AVG(total_spending)
      FROM customer_behavior
  )
ORDER BY cb.total_spending DESC;


--Customer Segmentation by Spending
SELECT
    customer_id,
    total_spending,
    CASE
        WHEN total_spending >= 10000 THEN 'Premium'
        WHEN total_spending >= 5000 THEN 'Gold'
        ELSE 'Regular'
    END AS customer_segment
FROM customer_behavior;

--Churn Rate by City

SELECT
    c.city,
    COUNT(CASE WHEN cb.churn_flag = 1 THEN 1 END) AS churned_customers,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(CASE WHEN cb.churn_flag = 1 THEN 1 END) * 100.0
        / COUNT(*),
        2
    ) AS churn_rate
FROM customers c
JOIN customer_behavior cb
ON c.customer_id = cb.customer_id
GROUP BY c.city
ORDER BY churn_rate DESC;	


--Retention Campaign Target List
SELECT
    c.customer_name,
    cb.total_spending,
    cb.last_order_days
FROM customers c
JOIN customer_behavior cb
ON c.customer_id = cb.customer_id
WHERE cb.last_order_days > 60
ORDER BY cb.total_spending DESC;

--Who are the Fastest Delivery Partners Based on Average Delivery Time
SELECT
    dp.partner_id,
    dp.partner_name,
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (o.delivered_time - o.order_time))/60
        )::numeric,
        2
    ) AS avg_delivery_time_minutes
FROM orders o
JOIN delivery_partners dp
ON o.partner_id = dp.partner_id
WHERE o.status = 'Delivered'
  AND o.delivered_time <> '2000-01-01 00:00:00'
GROUP BY dp.partner_id, dp.partner_name
HAVING COUNT(*) >= 10
ORDER BY avg_delivery_time_minutes ASC
LIMIT 10;
--Which Partners Handle the Highest Volume of Successful Deliveries


SELECT
    dp.partner_id,
    dp.partner_name,
    COUNT(*) AS successful_deliveries
FROM orders o
JOIN delivery_partners dp
ON o.partner_id = dp.partner_id
WHERE o.status = 'Delivered'
GROUP BY dp.partner_id, dp.partner_name
ORDER BY successful_deliveries DESC
LIMIT 10;


--Which Partners are Associated with the Most Cancellations or Delays
SELECT
    dp.partner_id,
    dp.partner_name,
    COUNT(*) AS cancellation_count
FROM orders o
JOIN delivery_partners dp
ON o.partner_id = dp.partner_id
WHERE o.status = 'Cancelled'
GROUP BY dp.partner_id, dp.partner_name
ORDER BY cancellation_count DESC
LIMIT 10;

--Most Delays
SELECT
    dp.partner_id,
    dp.partner_name,
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (o.delivered_time - o.order_time))/60
        )::numeric,
        2
    ) AS avg_delivery_time
FROM orders o
JOIN delivery_partners dp
ON o.partner_id = dp.partner_id
WHERE o.status = 'Delivered'
  AND o.delivered_time <> '2000-01-01 00:00:00'
GROUP BY dp.partner_id, dp.partner_name
ORDER BY avg_delivery_time DESC
LIMIT 10;


--Combined Performance Report
SELECT
    dp.partner_name,
    COUNT(CASE WHEN o.status='Delivered' THEN 1 END) AS successful_deliveries,
    COUNT(CASE WHEN o.status='Cancelled' THEN 1 END) AS cancellations,
    ROUND(
        AVG(
            CASE
                WHEN o.status='Delivered'
                THEN EXTRACT(EPOCH FROM (o.delivered_time - o.order_time))/60
            END
        )::numeric,
        2
    ) AS avg_delivery_time
FROM orders o
JOIN delivery_partners dp
ON o.partner_id = dp.partner_id
GROUP BY dp.partner_name
ORDER BY cancellations DESC, avg_delivery_time DESC;


--What is the Average Customer Rating Received per Delivery Partner
SELECT
    dp.partner_id,
    dp.partner_name,
    ROUND(
        AVG(r.customer_rating)::numeric,
        2
    ) AS avg_customer_rating
FROM delivery_partners dp
JOIN orders o
ON dp.partner_id = o.partner_id
JOIN ratings r
ON o.order_id = r.order_id
GROUP BY dp.partner_id, dp.partner_name
ORDER BY avg_customer_rating DESC;


--Top 10 Overall Performing Partners

SELECT
    dp.partner_name,
    COUNT(CASE WHEN o.status='Delivered' THEN 1 END) AS deliveries,
    ROUND(
        AVG(
            CASE
                WHEN o.status='Delivered'
                THEN EXTRACT(EPOCH FROM (o.delivered_time - o.order_time))/60
            END
        )::numeric,
        2
    ) AS avg_delivery_time,
    ROUND(
        AVG(r.customer_rating)::numeric,
        2
    ) AS avg_rating
FROM delivery_partners dp
JOIN orders o
ON dp.partner_id = o.partner_id
LEFT JOIN ratings r
ON o.order_id = r.order_id
GROUP BY dp.partner_name
ORDER BY avg_rating DESC, avg_delivery_time ASC

--Which Partners Receive Low Ratings Despite Fast Delivery
SELECT
    dp.partner_name,
    ROUND(
        AVG(EXTRACT(EPOCH FROM(o.delivered_time-o.order_time))/60)::numeric,
        2
    ) AS avg_delivery_time,
    ROUND(AVG(r.customer_rating)::numeric,2) AS avg_rating
FROM orders o
JOIN delivery_partners dp
ON o.partner_id=dp.partner_id
JOIN ratings r
ON o.order_id=r.order_id
WHERE o.status='Delivered'
GROUP BY dp.partner_name
ORDER BY avg_rating ASC;

--Delivery Partner Ranking

SELECT
    dp.partner_name,
    ROUND(
        AVG(EXTRACT(EPOCH FROM(o.delivered_time-o.order_time))/60)::numeric,
        2
    ) AS avg_delivery_time,
    RANK() OVER(
        ORDER BY AVG(EXTRACT(EPOCH FROM(o.delivered_time-o.order_time))/60)
    ) AS partner_rank
FROM orders o
JOIN delivery_partners dp
ON o.partner_id=dp.partner_id
WHERE o.status='Delivered'
GROUP BY dp.partner_name;







