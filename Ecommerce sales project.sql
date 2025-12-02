CREATE DATABASE ecommerce_project;
USE ecommerce_project;
CREATE TABLE ecommerce_sales (
    Row_ID INT,
    Order_ID VARCHAR(20),
    Year INT,
    Order_Date DATE,
    Ship_Date DATE,
    Ship_Mode VARCHAR(50),
    Customer_ID VARCHAR(20),
    Customer_Name VARCHAR(100),
    Segment VARCHAR(50),
    Country VARCHAR(50),
    City VARCHAR(50),
    State VARCHAR(50),
    Postal_Code VARCHAR(20),
    Region VARCHAR(50),
    Product_ID VARCHAR(50),
    Category VARCHAR(50),
    Sub_Category VARCHAR(50),
    Sales DECIMAL(10,2),
    Quantity INT,
    Discount DECIMAL(5,2),
    Profit DECIMAL(10,2),
	Product_Name VARCHAR(255)
);
show columns from ecommerce_sales;
select * from ecommerce_sales;

-- 1. Find total rows
Select 
    Count(*) 
From ecommerce_sales;

-- 2. get the unique ship Mode 
Select 
    Distinct Ship_Mode
From ecommerce_sales;

-- 3. count how many orders were placed
select 
   count(distinct Order_ID) 
From ecommerce_sales;

-- 4. Show total sales per category
Select 
    Category,
    SUM(Sales) as total_sales 
From ecommerce_sales
Group by Category;

-- 5. Find total sales, total profit, total quantity and  average discount
SELECT 
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity,
    AVG(Discount) * 100 AS Avg_Discount_Percent
FROM ecommerce_sales;

-- 6. Calculate overall profit margin (%)
SELECT 
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin_Percent
FROM ecommerce_sales;

-- 7. Show top 5 products by sales.
SELECT 
    Product_Name,
    SUM(Sales) AS Total_Sales
FROM ecommerce_sales
GROUP BY Product_Name
ORDER BY Total_Sales DESC
LIMIT 5;

-- 8. Yearly sales and profit trend
SELECT 
    Year,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM ecommerce_sales
GROUP BY Year
ORDER BY Year;

-- 9. Sales by region
SELECT 
    Region,
    SUM(Sales) AS Total_Sales
FROM ecommerce_sales
GROUP BY Region
ORDER BY Total_Sales DESC;

-- 10. Average discount per region
Select 
   Region, 
   AVG(Discount) as avg_discount 
from ecommerce_sales
group by Region;

-- 11. Find the state with highest total sales
SELECT 
    State, 
    SUM(Sales) AS total_sales 
FROM ecommerce_sales 
GROUP BY State 
ORDER BY total_sales DESC 
LIMIT 1;

-- 12. Total quantity of products sold per sub-category
SELECT 
    Sub_Category, 
    SUM(Quantity) AS total_quantity 
FROM ecommerce_sales
GROUP BY Sub_Category;

-- 13. Top 10 most profitable products
SELECT 
    Product_Name,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM ecommerce_sales
GROUP BY Product_Name
ORDER BY Total_Profit DESC
LIMIT 10;

-- 14. Orders by shipping mode
SELECT 
    Ship_Mode,
    COUNT( Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM ecommerce_sales
GROUP BY Ship_Mode
ORDER BY Total_Sales DESC;

-- 15. Sales and profit by category
SELECT 
    Category,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM ecommerce_sales
GROUP BY Category
ORDER BY Total_Sales DESC;

-- 16. Top 3 sub categories by profit in each category
Select * From (
   Select Category, Sub_Category, SUM(Profit) as total_profits,
	  RANK() OVER (PARTITION BY  Category ORDER BY SUM(Profit) Desc) as rk
From ecommerce_sales
group by Category, Sub_Category)
as ranked_subs
where rk <= 3;

-- 17. Sub-Category performance (profit margin)
SELECT 
    Sub_Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin_Percent
FROM ecommerce_sales
GROUP BY Sub_Category
ORDER BY Total_Profit DESC;

-- 18. Find the products with zero profit but non zero sales
SELECT 
    Product_Name, 
    Sales,
    Profit 
FROM ecommerce_sales 
WHERE Profit = 0 AND Sales > 0;

-- 19. Rank customers by Profit in each region
SELECT * FROM (
  SELECT Region, Customer_Name, SUM(Profit) AS total_profit,
         RANK() OVER (PARTITION BY Region ORDER BY SUM(Profit) DESC) AS rk
  FROM ecommerce_sales
  GROUP BY Region, Customer_Name
) AS region_customers;

-- 20. YoY Sales Growth using Window Function
WITH yearly_sales AS (
    SELECT 
        Year,
        SUM(Sales) AS Total_Sales
    FROM ecommerce_sales
    GROUP BY Year
)
SELECT 
    Year,
    Total_Sales,
    LAG(Total_Sales) OVER (ORDER BY Year) AS Prev_Year_Sales,
    ROUND((Total_Sales - LAG(Total_Sales) OVER (ORDER BY Year)) 
          / LAG(Total_Sales) OVER (ORDER BY Year) * 100, 2) AS YoY_Growth_Percent
FROM yearly_sales;

-- 21. Which states have the lowest average sales per order
SELECT
     State, AVG(sales_order) AS avg_sales
FROM (
  SELECT State, Order_ID, SUM(Sales) AS sales_order
  FROM ecommerce_sales
  GROUP BY State, Order_ID
) AS state_sales
GROUP BY State
ORDER BY avg_sales ASC;

-- 22. Write a CTE to find most profitable product in each sub-category.
WITH product_profit AS (
  SELECT Sub_Category, Product_Name, SUM(Profit) AS total_profit,
         RANK() OVER (PARTITION BY Sub_Category ORDER BY SUM(Profit) DESC) AS rk
  FROM ecommerce_sales
  GROUP BY Sub_Category, Product_Name
)
SELECT * FROM product_profit WHERE rk = 1;

