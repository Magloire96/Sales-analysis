
-- Observe Monthly sales and their percentage change form previous month
WITH ventes_ AS ( -- fisrt calculate revenue for each day. we conclude for 2017-02 a -22.7% loss to analyse
SELECT Quantity,Sales,Order_Date,DATE_FORMAT(Order_Date,'%Y-%m') AS Month_, (Sales*Quantity) AS Vente 
FROM retail_sales
-- To get Monthly variations for every region
/* WHERE Region='Central' -- Order_Date BETWEEN '2017-02-01' AND '2017-03-01' AND  
   on 2017-02  West(-9.1) Central(-57.1)  East(-21.2)  South(31) */ 
)
SELECT Month_, ROUND(SUM(Vente), 2) AS Monthly_Revenue,
 ROUND(((SUM(Vente)-LAG(SUM(Vente)) OVER(ORDER BY Month_))*100/
LAG(SUM(Vente)) OVER(ORDER BY Month_) ),1) AS Percentage_change 
FROM ventes_ 
GROUP BY Month_ ;

-- on 2017-02  Central(-57.1)  East(-21.2) West(-9.1) South(31)  
-- We analyse each category for each region
SELECT DATE_FORMAT(Order_Date,'%Y-%m') AS Month_,SUM(Sales*Quantity) As Total_units_sold ,
ROUND(((SUM(Sales*Quantity)-LAG(SUM(Sales*Quantity)) OVER(ORDER BY DATE_FORMAT(Order_Date,'%Y-%m')))*100/
LAG(SUM(Sales*Quantity)) OVER(ORDER BY DATE_FORMAT(Order_Date,'%Y-%m')) ),1) AS Percentage_change
-- SUM(Holiday) AS Numb_holidays
FROM retail_sales 
WHERE Category='Furniture'  AND Region='Central'  -- Furniture () Office Supplies () Technology ()
 GROUP BY Month_
;-- on 2017-02 (-22.7% )  Central(-57.1)  East(-21.2) West(-9.1) South(31) 
-- WEST:    Furniture (-29.5) Office Supplies (87.7)  Technology (-35.3)
-- Central: Furniture (-52.3) Office Supplies (-86.9) Technology (46.4)
-- East:    Furniture (89)    Office Supplies (-46.7) Technology (-33)
-- South:   Furniture (10.7)  Office Supplies (356.5) Technology (2.9)

-- find revenue for each Region and quantity for each category
SELECT Region,Category, ROUND(SUM(Total_sales),2) AS Revenue_generated, SUM(Quantity) AS Total_quantity, COUNT(Order_ID) AS Total_orders
FROM retail_sales 
WHERE  Order_Date BETWEEN '2017-02-01' AND '2017-03-01' -- Region='Central' AND
GROUP BY  Region,Category
-- ORDER BY Revenue_generated DESC
;
-- To find high margin products 
SELECT  -- on 2017-02 (-22.7% )  Central(-57.1)  East(-21.2) West(-9.1) South(31)
    Product_ID,
    SUM(Quantity) AS total_units_sold,
    SUM(Total_sales) AS total_revenue,
    ROUND(( (SUM(Sales) - SUM(Cost)) / SUM(Sales)), 2) AS revenue_per_unit
FROM retail_sales              -- Furniture () Office Supplies () Technology ()
WHERE Order_Date BETWEEN '2017-02-01' AND '2017-03-01'AND Region='Central' -- AND Category='Furniture'
GROUP BY Product_ID
HAVING revenue_per_unit > 0.3 -- AND total_revenue > 70000 -- Adjust threshold based on what seems high
ORDER BY   total_revenue DESC;
-- Central: Office Supplies(OFF-BI-10003291,OFF-BI-10001787,OFF-BI-10000546 ,Furniture:FUR-FU-10004020,FUR-TA-10001932
-- West:Furniture;FUR-BO-10003546,FUR-TA-10001039,FUR-BO-10001972,Technology;TEC-AC-10001114,TEC-AC-10000682
-- East;Technology;TEC-PH-10000923,TEC-PH-10002293,Office Supplies:OFF-BI-10003650,OFF-BI-10001525,OFF-PA-10002137,OFF-BI-10002353,
-- Furniture FUR-FU-10001847 FUR-TA-10001086
-- South:Technology;TEC-MA-10002178

-- Query to get monthly sales frequency per product Category:
SELECT 
    Product_ID,DAY(Order_Date) AS Daily,
    SUM(Quantity) AS total_quantity_sold
FROM retail_sales
WHERE Order_Date BETWEEN '2017-02-01' AND '2017-03-01'-- AND Region='Central'  AND Category='Technology'
GROUP BY Daily, product_id
-- HAVING total_quantity_sold > 5
ORDER BY Daily ASC,total_quantity_sold DESC ;

-- Number of orders by Customers
SELECT Customer_Name, COUNT(Order_ID) AS Number_orders
FROM retail_sales
GROUP BY Customer_Name 
ORDER BY Number_orders DESC
;
-- Number of orders by Category
SELECT Sub_Category, COUNT(Order_ID) AS Number_orders
FROM retail_sales
GROUP BY Sub_Category 
ORDER BY Number_orders DESC
;
-- Number of orders by City
SELECT City, COUNT(Order_ID) AS Number_orders
FROM retail_sales
WHERE Region= 'Central'
GROUP BY City 
ORDER BY Number_orders DESC
;
-- Total amount of money spent by each Customers/ can also segment by region or date
SELECT Customer_Name, ROUND(SUM(Total_sales), 2) AS Amount_spent,
COUNT(Order_ID) AS Number_orders, SUM(Quantity) AS Quantity_orders
FROM retail_sales
WHERE Order_Date BETWEEN '2017-02-01' AND '2017-03-01'  AND Region='Central'  
GROUP BY Customer_Name 
ORDER BY Amount_spent DESC
;
-- Top 10 Best-selling products / can filter by region
SELECT Product_Name, SUM(Quantity) AS Quantity_orders, ROUND(SUM(Total_sales), 2) AS Amount_spent
FROM retail_sales
WHERE Order_Date BETWEEN '2017-02-01' AND '2017-03-01' -- AND Region='South' Region='Central'
GROUP BY Product_Name 
ORDER BY Quantity_orders DESC LIMIT 10
;
-- Not Returned percentage rate by sub-category/ can filter by region
WITH Returned AS(
SELECT Sub_Category, COUNT(Order_ID) AS Number_returns
FROM retail_sales
WHERE Returned = 'Yes' AND Order_Date BETWEEN '2017-02-01' AND '2017-03-01'  -- AND Region='Central'
GROUP BY Sub_Category 
),
No_returns AS(
SELECT Sub_Category, COUNT(Order_ID) AS No_returns
FROM retail_sales
WHERE Returned = 'Not' AND Order_Date BETWEEN '2017-02-01' AND '2017-03-01' -- AND Region='Central'
GROUP BY Sub_Category 
)
SELECT R.Sub_Category, No_returns/(No_returns+Number_returns)*100 AS Not_Returned
FROM Returned R
JOIN No_returns NR ON R.Sub_Category = NR.Sub_Category
ORDER BY Not_Returned DESC
;
-- Relationship between discount and profit
SELECT Sub_Category,Product_ID,Product_Name, SUM(Quantity) AS Quantity_orders, ROUND(AVG(Discount), 2) AS Average_Discount,
ROUND(AVG(Profit), 2) AS Average_Profit
FROM retail_sales
WHERE  Order_Date BETWEEN '2017-02-01' AND '2017-03-01'AND Region='Central'
GROUP BY Product_ID,Product_Name ,Sub_Category
ORDER BY Average_Discount DESC -- LIMIT 10
;
-- customer analysis
-- how many monthly active customers each month
SELECT DATE_FORMAT(Order_Date,'%Y-%m') AS Month_,COUNT(Customer_ID) AS Total_customers,
 ROUND(((COUNT(Customer_ID)-LAG(COUNT(Customer_ID)) OVER(ORDER BY DATE_FORMAT(Order_Date,'%Y-%m')))*100/
LAG(COUNT(Customer_ID)) OVER(ORDER BY DATE_FORMAT(Order_Date,'%Y-%m')) ),1) AS User_Growth,
 ROUND(AVG(Discount), 2) AS Average_Discount
FROM retail_sales 
GROUP BY Month_ ;
-- How many new and old customers in each month
WITH FirstPurchase AS (
    SELECT 
        Customer_ID,
        MIN(DATE_FORMAT(Order_Date,'%Y-%m')) AS First_Month
    FROM retail_sales
    GROUP BY Customer_ID
),
MonthlyPurchases AS (
    SELECT 
        Customer_ID,
        DATE_FORMAT(Order_Date,'%Y-%m') AS Purchase_Month
    FROM retail_sales
)
SELECT 
    mp.Purchase_Month,
    COUNT(DISTINCT CASE WHEN fp.First_Month = mp.Purchase_Month THEN mp.Customer_ID END) AS New_Customers,
    COUNT(DISTINCT CASE WHEN fp.First_Month < mp.Purchase_Month THEN mp.Customer_ID END) AS Old_Customers
FROM MonthlyPurchases mp
JOIN FirstPurchase fp ON mp.Customer_ID = fp.Customer_ID
GROUP BY mp.Purchase_Month
ORDER BY mp.Purchase_Month;


-- Which customer segment takes the most proportion?
WITH Total AS(
SELECT COUNT(*) AS totals, SUM(Total_sales) AS Total_sale
FROM retail_sales 
WHERE  Order_Date BETWEEN '2017-02-01' AND '2017-03-01'
)
SELECT Segment, COUNT(Order_ID) AS Number_orders,
COUNT(Order_ID) /totals AS Segment_proportion,ROUND(SUM(Total_sales),2) AS Sales,
ROUND(SUM(Total_sales) /Total_sale,2) AS Sale_proportion
FROM retail_sales r
CROSS JOIN Total t
GROUP BY Segment ;

SET @reference_date = (SELECT MAX(Order_Date) FROM retail_sales);
-- Customer Segmentation by RFM approach for every period
SELECT Customer_Name, MAX(Order_Date) AS last_purchase,
@reference_date AS Previous,
DATEDIFF(@reference_date, MAX(Order_Date)) AS Recency, 
 COUNT(*) AS Frequency,  ROUND(SUM(Total_sales), 2) AS Monetary
FROM retail_sales
GROUP BY Customer_Name
ORDER BY Frequency DESC
;
-- Step 1: Set reference date (e.g., today or last transaction date in the data)
SET @reference_date = (SELECT MAX(Order_Date) FROM retail_sales WHERE Order_Date BETWEEN '2017-02-01' AND '2017-03-01');
-- You can rank customers using quintiles (or percentiles) to assign R, F, M scores from 1 (low) to 5 (high).
WITH RFM AS (
    SELECT 
        Customer_ID,DATE_FORMAT(Order_Date,'%Y-%m') AS Purchase_Month,
        DATEDIFF(@reference_date, MAX(Order_Date)) AS Recency,
        COUNT(*) AS Frequency,
        ROUND(SUM(Total_sales),2) AS Monetary
    FROM retail_sales
    WHERE  Order_Date BETWEEN '2017-02-01' AND '2017-03-01'
    -- WHERE Customer_ID ='CM-11815'
    GROUP BY Purchase_Month, Customer_ID
   
),
RFM_Scored AS (
    SELECT 
        Customer_ID, Recency, Frequency, Monetary, Purchase_Month,
        NTILE(5) OVER (PARTITION BY Purchase_Month ORDER BY Recency DESC) AS R_Score,  -- Lower recency = better (score 5)
        NTILE(5) OVER (PARTITION BY Purchase_Month ORDER BY Frequency ASC) AS F_Score, -- More frequent = better
        NTILE(5) OVER (PARTITION BY Purchase_Month ORDER BY Monetary ASC) AS M_Score   -- Higher spending = better

    FROM RFM
    
),
Segmented AS (
    SELECT *,
        CONCAT(R_Score, F_Score, M_Score) AS RFM_Code,

        -- Simplified segmentation based on R and F
        CASE 
            WHEN R_Score >= 4 AND F_Score >= 4 THEN 'Champion'
            WHEN R_Score >= 3 AND F_Score >= 3 THEN 'Loyal Customer'
            WHEN R_Score >= 4 AND F_Score <= 2 THEN 'Recent Customer'
            WHEN R_Score = 3 AND F_Score <= 2 THEN 'Potential Loyalist'
            WHEN R_Score = 2 THEN 'At Risk'
            WHEN R_Score = 1 AND F_Score >= 3 THEN 'Can’t Lose Them'
            WHEN R_Score = 1 AND F_Score <= 2 THEN 'Hibernating'
            ELSE 'Other'
        END AS RFM_Segment_Label

    FROM RFM_Scored
)
SELECT 
    Customer_ID,
    Purchase_Month,
    Recency,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,
    RFM_Code,
    RFM_Segment_Label
FROM Segmented
ORDER BY Purchase_Month, Customer_ID;

SELECT *,
       CONCAT(R_Score, F_Score, M_Score) AS RFM_Segment
FROM RFM_Scored -- RFM_Scored
ORDER BY Purchase_Month ,RFM_Segment;

-- re-occuring product bought during the period
SELECT Product_ID, MIN(Order_Date) AS First_Order, MAX(Order_Date) AS Last_Order, COUNT(*)
FROM retail_sales
WHERE  Order_Date BETWEEN '2017-02-01' AND '2017-03-01' -- Product_ID = 'OFF-BI-10001116'AND
GROUP BY Product_ID
HAVING COUNT(*) >1;

-- New vs Returning customers (this is re-occuring buyers during the month) // we see no customer bought twice during the month
WITH firsts AS (
  SELECT Order_Date,Customer_ID, MIN(Order_Date) AS first_order_date
  FROM retail_sales GROUP BY Order_Date,Customer_ID -- GROUP BY 1
)
SELECT
  DATE(Order_Date) AS day,
  COUNT(DISTINCT CASE WHEN Order_Date = first_order_date THEN Customer_ID END) AS new_customers,
  COUNT(DISTINCT CASE WHEN Order_Date > first_order_date THEN Customer_ID END) AS returning_customers
FROM firsts 
WHERE Order_Date BETWEEN '2017-02-01' AND '2017-03-01'
GROUP BY day
ORDER BY 1;

-- Cities with largest order Top 5
SELECT City,SUM(Quantity) AS Quantity_Sold,COUNT(DISTINCT Product_ID) AS NumberCustomers
FROM retail_sales
WHERE  Region= 'Central' --  City= 'Henderson' AND Order_Date BETWEEN '2017-02-01' AND '2017-03-01'
GROUP BY City
ORDER BY Quantity_Sold DESC
LIMIT 5
;
-- product appearance in dataset
SELECT Product_ID,SUM(Quantity) AS Quantity_Sold,COUNT(DISTINCT Order_ID) as total
FROM retail_sales
-- WHERE City= 'Henderson' -- Region= 'Central' AND Order_Date BETWEEN '2017-02-01' AND '2017-03-01'
GROUP BY Product_ID
ORDER BY total DESC
LIMIT 15
;
-- for each best seller product in january 2017 ,calculate sales,profit, controibution of profit and sales for the month of january 2017 against february
WITH monthly_perf AS (
    SELECT
        Product_ID,
        DATE_FORMAT(Order_Date, '%Y-%m') AS YearMonth,
        SUM(Total_sales) AS Sales,
        SUM(Profit) AS Profit,
        AVG(Sales) AS Avg_Price,
        AVG(Cost) AS Avg_Cost
    FROM retail_sales
    GROUP BY Product_ID, DATE_FORMAT(Order_Date, '%Y-%m')
), pivot_perf AS ( -- pivot to calculate each parameter for each month
    SELECT
        Product_ID,
        MAX(CASE WHEN YearMonth = '2017-01' THEN Sales END) AS Sales_2017_01,
        MAX(CASE WHEN YearMonth = '2017-01' THEN Profit END) AS Profit_2017_01,
        MAX(CASE WHEN YearMonth = '2017-01' THEN Avg_Price END) AS Avg_Price_2017_01,
        MAX(CASE WHEN YearMonth = '2017-01' THEN Avg_Cost END) AS Avg_Cost_2017_01,
        MAX(CASE WHEN YearMonth = '2017-02' THEN Sales END) AS Sales_2017_02,
        MAX(CASE WHEN YearMonth = '2017-02' THEN Profit END) AS Profit_2017_02,
        MAX(CASE WHEN YearMonth = '2017-02' THEN Avg_Price END) AS Avg_Price_2017_02,
        MAX(CASE WHEN YearMonth = '2017-02' THEN Avg_Cost END) AS Avg_Cost_2017_02
    FROM monthly_perf
    GROUP BY Product_ID
), good_perf_jan AS ( -- only get products in january that generated profit
    SELECT *
    FROM pivot_perf
    WHERE Sales_2017_01 > 0
      AND Profit_2017_01 > 0
), totals AS (  -- get total for those products
    SELECT
        SUM(Sales_2017_01) AS Total_Sales_Jan,
        SUM(Profit_2017_01) AS Total_Profit_Jan,
        SUM(Sales_2017_02) AS Total_Sales_Feb,
        SUM(Profit_2017_02) AS Total_Profit_Feb
    FROM good_perf_jan
)
SELECT  -- final computation
    g.Product_ID,
    p.Product_Name,
    g.Sales_2017_01,
    ROUND((g.Sales_2017_01 / t.Total_Sales_Jan) * 100,2) AS SalesShare_Jan_Pct,
    ROUND((g.Sales_2017_02 / t.Total_Sales_Feb) * 100,2) AS SalesShare_Feb_Pct,
    g.Profit_2017_01,
    g.Sales_2017_02,
    g.Profit_2017_02,
    (g.Profit_2017_01 / t.Total_Profit_Jan) * 100 AS ProfitShare_Jan_Pct,
    (g.Profit_2017_02 / t.Total_Profit_Feb) * 100 AS ProfitShare_Feb_Pct,
    (g.Avg_Price_2017_02 - g.Avg_Price_2017_01) AS Price_Change,
    ((g.Avg_Price_2017_02 - g.Avg_Price_2017_01) / g.Avg_Price_2017_01) * 100 AS Price_Change_Pct,
    (g.Avg_Cost_2017_02 - g.Avg_Cost_2017_01) AS Cost_Change,
    ((g.Avg_Cost_2017_02 - g.Avg_Cost_2017_01) / g.Avg_Cost_2017_01) * 100 AS Cost_Change_Pct
FROM good_perf_jan g
JOIN totals t ON 1=1
JOIN (SELECT DISTINCT Product_ID, Product_Name FROM retail_sales) p
    ON g.Product_ID = p.Product_ID
ORDER BY g.Sales_2017_01 DESC ;




