CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

# ------------------------------------------------------------------------------------------------------
# KPI'S Query #

# Order Status Count
SELECT Order_Status,
	   COUNT(*) 
FROM sales 
GROUP BY Order_Status;

# Total revenue (Delivered only)
SELECT SUM(Total_Amount) 
FROM sales 
WHERE Order_Status = 'Delivered';

# Delivered orders and AOV
SELECT COUNT(*),
	   SUM(Total_Amount),
       Sum(Total_Amount)/COUNT(*)
FROM sales 
WHERE Order_Status = 'Delivered';

# Cancellation and Returned Rates
SELECT ROUND(AVG(Order_Status = 'Cancelled') * 100, 1) AS cancel_rate,
	   ROUND(AVG(Order_Status = 'Returned') * 100, 1) AS return_rate
FROM sales;
# ----------------------------------------------------------------------------------------------------------
# Queries for all the Business Questions #

# Monthly Revenue.
SELECT YEAR(Order_Date) AS yr,
	   MONTH(Order_Date) AS mth, 
       SUM(Total_Amount) AS revenue 
FROM sales
WHERE Order_Status = 'Delivered' 
GROUP BY YEAR(Order_Date), MONTH(Order_Date)
ORDER BY yr, mth;

# Revenue by Category.
SELECT p.Category,
	   SUM(s.Total_Amount) AS revenue
FROM sales s
JOIN products p ON s.Product_ID = p.Product_ID
WHERE s.Order_Status = 'Delivered'
GROUP BY p.Category
ORDER BY revenue DESC;

# Units Sold by Category.
SELECT p.Category,
	   SUM(s.Quantity) AS units
FROM sales s
JOIN products p ON s.Product_ID = p.Product_ID
WHERE s.Order_Status = 'Delivered'
GROUP BY p.Category
ORDER BY units DESC;

# Cancelled and Returned Share by Category
SELECT p.Category,
	   ROUND(AVG(Order_Status = 'Cancelled') * 100, 1) AS cancel_rate,
	   ROUND(AVG(Order_Status = 'Returned') * 100, 1) AS return_rate
FROM sales s
JOIN products p ON s.Product_ID = p.Product_ID
GROUP BY p.Category;

# Cancelled and Returned Share by Payment_Mode
SELECT Payment_Mode,
	   ROUND(AVG(Order_Status = 'Cancelled') * 100, 2) AS cancel_rate,
	   ROUND(AVG(Order_Status = 'Returned') * 100, 2) AS return_rate
FROM sales
GROUP BY Payment_Mode;

# Revenue Share by Payment Mode
SELECT Payment_Mode,
	   SUM(Total_Amount) AS revenue,
       ROUND(SUM(Total_Amount) / (SELECT SUM(Total_Amount) FROM sales 
								WHERE Order_Status = 'Delivered') * 100, 2) AS share_pct
FROM sales
WHERE Order_Status = 'Delivered'
GROUP BY Payment_Mode
ORDER BY share_pct DESC;

# Revenue by Age Group
SELECT c.Age_Group,
	   SUM(s.Total_Amount) AS revenue
FROM sales s
JOIN customers c ON s.Customer_ID = c.Customer_ID
WHERE s.Order_Status = 'Delivered'
GROUP BY c.Age_Group
ORDER BY revenue DESC;

# How many customers are in each age group
SELECT Age_Group, 
	   COUNT(*) AS customers
FROM customers
GROUP BY Age_Group
ORDER BY customers DESC;

# Revenue per registered customer (LEFT JOIN keeps customers with no Delivered order)
SELECT c.Age_Group,
       SUM(s.Total_Amount) AS revenue,
       COUNT(DISTINCT c.Customer_ID) AS customers,
       ROUND(SUM(s.Total_Amount) / COUNT(DISTINCT c.Customer_ID), 2) AS rev_per_customer
FROM customers c
LEFT JOIN sales s
       ON s.Customer_ID = c.Customer_ID
      AND s.Order_Status = 'Delivered'
GROUP BY c.Age_Group
ORDER BY rev_per_customer DESC;

# Revenue by State
SELECT  c.State,
		SUM(s.Total_Amount) AS revenue
FROM sales s 
JOIN customers c ON s.Customer_ID = c.Customer_ID
WHERE s.Order_Status = 'Delivered'
GROUP BY c.State
ORDER BY revenue DESC LIMIT 5;

# Revenue by City
SELECT c.City,
	   SUM(s.Total_Amount) AS revenue
FROM sales s
JOIN customers c ON s.Customer_ID = c.Customer_ID
WHERE s.Order_Status = 'Delivered'
GROUP BY c.City
ORDER BY revenue DESC LIMIT 5;

# The Average Order Value For Each Coupon Code
SELECT Coupon_Code,
	   COUNT(*) AS orders,
       ROUND(AVG(Order_Value), 2) AS avg_order_value
FROM sales
GROUP BY Coupon_Code
ORDER BY avg_order_value DESC;

# Average Discount Per Coupon
SELECT Coupon_Code,
	   COUNT(*) AS orders,
       ROUND(AVG(Order_Value), 2) AS avg_order_value,
       ROUND(AVG(Coupon_Discount), 2) AS avg_discount
FROM sales
GROUP BY Coupon_Code
ORDER BY avg_order_value DESC;

# Average Delivery Time
SELECT ROUND(AVG(DATEDIFF(Delivery_Date, Order_Date)), 2) AS avg_delivery_days
FROM sales
WHERE Order_Status = 'Delivered';

# Delivery Time by State
SELECT c.State,
	   ROUND(AVG(DATEDIFF(s.Delivery_Date, s.Order_Date)), 5) AS avg_delivery_days
FROM sales s 
JOIN customers c ON s.Customer_ID = c.Customer_ID
WHERE s.Order_Status = 'Delivered'
GROUP BY c.State
ORDER BY avg_delivery_days DESC;

# Discount Band vs Units per Product
SELECT CASE
           WHEN Discount_Percent BETWEEN 5 AND 15 THEN '05-15%'
           WHEN Discount_Percent BETWEEN 16 AND 25 THEN '16-25%'
           WHEN Discount_Percent BETWEEN 26 AND 35 THEN '26-35%'
           WHEN Discount_Percent BETWEEN 36 AND 50 THEN '36-50%'
           ELSE 'other'
       END AS band,
       COUNT(*) AS products
FROM products
GROUP BY band
ORDER BY band;

# Units per Product by Band
SELECT CASE
           WHEN p.Discount_Percent BETWEEN 5 AND 15 THEN '05-15%'
           WHEN p.Discount_Percent BETWEEN 16 AND 25 THEN '16-25%'
           WHEN p.Discount_Percent BETWEEN 26 AND 35 THEN '26-35%'
           WHEN p.Discount_Percent BETWEEN 36 AND 50 THEN '36-50%'
           ELSE 'other'
       END AS band,
       SUM(s.Quantity) AS units,
       COUNT(DISTINCT p.Product_ID) AS products,
       ROUND(SUM(s.Quantity) / COUNT(DISTINCT p.Product_ID), 2) AS units_per_product
FROM products p
JOIN sales s ON s.Product_ID = p.Product_ID
WHERE s.Order_Status = 'Delivered'
GROUP BY band
ORDER BY band;