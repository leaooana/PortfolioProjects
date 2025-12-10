-- Calculate Key Performance Indicators
SELECT 
    ROUND(SUM(sales), 2) AS Total_Sales,
    ROUND(SUM(profit), 2) AS Total_Profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS Profit_Margin_Percent
FROM orders;
-- SUM() aggregates all rows. The ROUND(2) function formats numbers to two decimal places for a clean look.


-- Analyze monthly trends to see growth patterns
SELECT 
    DATE_FORMAT(`Order Date`, '%Y-%m') order_date,
    ROUND(SUM(sales), 2) AS Monthly_Sales,
    ROUND(SUM(profit), 2) AS Monthly_Profit
FROM orders
GROUP BY order_date
ORDER BY order_date;

-- DATE_FORMAT() extracts the year and month for grouping. GROUP BY is essential for time series analysis.

-- Compare categories to see which drives the business
SELECT 
    category,
    ROUND(SUM(sales), 2) AS Category_Sales,
    ROUND(SUM(profit), 2) AS Category_Profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS Category_Margin_Percent,
    CASE 
        WHEN SUM(profit)/SUM(sales)*100 > 15 THEN 'High'
        WHEN SUM(profit)/SUM(sales)*100 > 10 THEN 'Medium'
        WHEN SUM(profit)/SUM(sales)*100 > 5 THEN 'Fair'
        ELSE 'Low'
    END AS profitability_Indicator
FROM orders
GROUP BY category
ORDER BY Category_Sales DESC;

-- Top and bottom performers by region
SELECT 
    region,
    ROUND(SUM(sales), 2) AS Regional_Sales,
    ROUND(SUM(profit), 2) AS Regional_Profit
FROM orders
GROUP BY region
ORDER BY Regional_Profit DESC;

-- Top performers by State
SELECT 
    state,
    ROUND(SUM(sales), 2) AS State_Sales,
    ROUND(SUM(profit), 2) AS State_Profit
FROM orders
GROUP BY state
ORDER BY State_Profit DESC
LIMIT 10;

-- Value by Customer Segment
SELECT 
    segment,
    COUNT(DISTINCT `customer id`) AS Customer_Count,
    ROUND(SUM(sales), 2) AS Total_Sales,
    ROUND(AVG(sales), 2) AS Avg_Sales_Per_Customer
FROM orders
GROUP BY segment
ORDER BY Total_Sales DESC;

-- Top 10 Customers by Profit
SELECT 
    `customer id`,
    `customer name`,
    ROUND(SUM(sales), 2) AS Total_Sales,
    ROUND(SUM(profit), 2) AS Total_Profit
FROM orders
GROUP BY `customer id`, `customer name`
ORDER BY Total_Profit DESC
LIMIT 10;

-- Using COUNT(DISTINCT) to count unique customers correctly. LIMIT is crucial for "Top Customer" analysis.

-- Top 10 Best-Selling Products by Quantity
SELECT 
    `product id`,
    `product name`,
    SUM(quantity) AS Total_Quantity_Sold
FROM orders
GROUP BY `product id`, `product name`
ORDER BY Total_Quantity_Sold DESC
LIMIT 10;

-- Top 10 Least Profitable Products (Problem Products)
SELECT 
    `product id`,
    `product name`,
    category,
    `sub-category`,
    ROUND(SUM(profit), 2) AS Total_Profit
FROM orders
GROUP BY `product id`, `product name`, category, `sub-category`
HAVING Total_Profit < 0 -- HAVING filters aggregated results!
ORDER BY Total_Profit ASC -- ASC sorts negative numbers first (most negative)
LIMIT 10;

-- a) Average Shipping Time
SELECT 
    AVG(DATEDIFF(`ship date`, `order date`)) AS Avg_Shipping_Days
FROM orders
WHERE `ship date` >= `order date`;

-- Profitability by Shipping Mode
SELECT 
    `ship mode`,
    COUNT(`order id`) AS Orders_Count,
    ROUND(AVG(DATEDIFF(`ship date`, `order date`)), 1) AS Avg_Shipping_Days,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS Profit_Margin_Percent
FROM orders
GROUP BY `ship mode`
ORDER BY Avg_Shipping_Days;

-- DATEDIFF() calculates the difference in days.

-- Overall Return Rate
SELECT 
    COUNT(DISTINCT o.`order id`) AS Total_Orders,
    COUNT(DISTINCT r.`order id`) AS Returned_Orders,
    ROUND((COUNT(DISTINCT r.`order id`) / COUNT(DISTINCT o.`order id`)) * 100, 2) AS Return_Rate_Percent
FROM orders AS o
LEFT JOIN returns AS r ON o.`order id` = r.`order id`; -- LEFT JOIN keeps all orders

-- Products with Highest Return Rates
SELECT 
    o.`Product ID`,
    o.`product name`,
    o.category,
    COUNT(DISTINCT o.`order id`) AS Times_Ordered,
    COUNT(DISTINCT r.`order id`) AS Times_Returned,
    ROUND((COUNT(DISTINCT r.`order id`) / COUNT(DISTINCT o.`order id`)) * 100, 2) AS Return_Rate_Percent
FROM orders as o
LEFT JOIN returns AS r ON o.`order id` = r.`order id`
GROUP BY o.`product id`, o.`product name`, o.category
HAVING Times_Ordered > 10
ORDER BY Return_Rate_Percent DESC
LIMIT 10;

CREATE VIEW Return_Forcast AS
SELECT 
    o.`Product ID`,
    o.`product name`,
    o.category,
    COUNT(DISTINCT o.`order id`) AS Times_Ordered,
    COUNT(DISTINCT r.`order id`) AS Times_Returned,
    ROUND((COUNT(DISTINCT r.`order id`) / COUNT(DISTINCT o.`order id`)) * 100, 2) AS Return_Rate_Percent
FROM orders as o
LEFT JOIN returns AS r ON o.`order id` = r.`order id`
GROUP BY o.`product id`, o.`product name`, o.category
HAVING Times_Ordered > 10
ORDER BY Return_Rate_Percent DESC
LIMIT 10;

CREATE VIEW Shipping_profit AS 
SELECT 
    `ship mode`,
    COUNT(`order id`) AS Orders_Count,
    ROUND(AVG(DATEDIFF(`ship date`, `order date`)), 1) AS Avg_Shipping_Days,
    ROUND(SUM(profit) / SUM(sales) * 100, 2) AS Profit_Margin_Percent
FROM orders
GROUP BY `ship mode`
ORDER BY Avg_Shipping_Days;

CREATE VIEW Best_performing AS
SELECT 
    `product id`,
    `product name`,
    SUM(quantity) AS Total_Quantity_Sold
FROM orders
GROUP BY `product id`, `product name`
ORDER BY Total_Quantity_Sold DESC
LIMIT 10; 

CREATE VIEW Category_profit AS 
SELECT 
    category,
    ROUND(SUM(sales), 2) AS Category_Sales,
    ROUND(SUM(profit), 2) AS Category_Profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS Category_Margin_Percent,
    CASE 
        WHEN SUM(profit)/SUM(sales)*100 > 15 THEN 'High'
        WHEN SUM(profit)/SUM(sales)*100 > 10 THEN 'Medium'
        WHEN SUM(profit)/SUM(sales)*100 > 5 THEN 'Fair'
        ELSE 'Low'
    END AS profitability_Indicator
FROM orders
GROUP BY category
ORDER BY Category_Sales DESC;

CREATE VIEW Monthly_trend AS
SELECT 
    DATE_FORMAT(`Order Date`, '%Y-%m') order_date,
    ROUND(SUM(sales), 2) AS Monthly_Sales,
    ROUND(SUM(profit), 2) AS Monthly_Profit
FROM orders
GROUP BY order_date
ORDER BY order_date;