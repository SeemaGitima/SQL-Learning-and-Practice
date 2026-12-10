/* ==============================================================================
   SQL Window Aggregate Functions
-------------------------------------------------------------------------------
   These functions allow you to perform aggregate calculations over a set 
   of rows without the need for complex subqueries. They enable you to compute 
   counts, sums, averages, minimums, and maximums while still retaining access 
   to individual row details.

   Table of Contents:
    1. COUNT
    2. SUM
    3. AVG
    4. MAX / MIN
    5. ROLLING SUM & AVERAGE Use Case
===============================================================================
*/

/* ============================================================
   SQL WINDOW AGGREGATION | COUNT
-- Returns the number of rows within a window
-- counts all the rows in a table,regardless of whether any value is NULL
-- counts the number of non-NULL values in the column ]
--  counts the number of vlaues in a coulmn, regardless of their datatypes.
   ============================================================ */
/* 
   Find the Total Number of Orders
*/
SELECT
COUNT(*) Tot_Orders
FROM Sales.Orders;
/*
    Find the Total Number of Orders 
    Additionally provide details such OrderId, OrderDate
*/
SELECT
    OrderID,
    OrderDate,
    COUNT(*) OVER() Tot_Orders
FROM Sales.Orders;
/* TASK : 1
    Find the Total Number of Orders 
    Find the Total Number of Orders for Each Customer
    Additionally provide details such OrderId, OrderDate
*/

SELECT
    OrderID,
    OrderDate,
    COUNT(*) OVER() Tot_Orders,
    COUNT(*) OVER(PARTITION BY CustomerID) OrderByCustomers
FROM Sales.Orders;
/*  
    Find the total number of customers,
    additionally provide all customer's details
*/
SELECT
    *,
    COUNT(*) OVER() AS Total_Customers
FROM Sales.Customers;

/* TASK 2:
   - Find the Total Number of Customers
   - Find the Total Number of Scores for Customers
   - Find the Total Number of Countries
*/
SELECT
    *,
    COUNT(*) OVER() AS Total_Customers,
    COUNT(1) OVER() AS Total_Customers_One,
    COUNT(Score) OVER() AS TOT_Scores,
    COUNT(Country) OVER() AS TOT_COuntries
FROM Sales.Customers;

/* ========================================================================
              DATA QUALITY ISSUE
-- Duplicate leads to inaccurate in analysis 
-- COUNT() can be used to identify duplicates
======================================================================== */
--Check whether the table 'Orders' contains any duplicate rows
SELECT
    OrderID,
    COUNT(*) OVER(PARTITION BY OrderID) AS CHECk_Duplicates
FROM Sales.Orders;

/* TASK 3:
   Check whether the table 'OrdersArchive' contains any duplicate rows
*/
SELECT
* 
FROM
(   SELECT
    OrderID,
    COUNT(OrderID) OVER(PARTITION BY OrderId)AS CHECk_Duplicates
FROM Sales.OrdersArchive
) t 
WHERE CHECk_Duplicates > 1;

/* COUNT USE CASES :
#1 OverAll Analysis
#2 Category Analysis
#3 Quality Checks: Identify NULLs
#4 Quality Checks : Identify duplicates
*/

/* ============================================================
   SQL WINDOW AGGREGATION | SUM
   ============================================================ */

/* TASK 4:
   - Find the Total Sales Across All Orders 
   - and Find the Total Sales for Each Product
   - Additionally, provide details such as OrderID and OrderDate
*/
SELECT
    OrderID,
    OrderDate,
    Sales,
    SUM(Sales) OVER() AS Tot_Sales,
    SUM(Sales) OVER(PARTITION BY ProductID) AS Tot_SalesByProducts
FROM Sales.Orders;

/* ==========================================================================
Comparision Use Cases 
 - Compare the current value and aggregate value of window Functions
========================================================================== */

/* TASK 5:
   Find the Percentage Contribution of Each Product's Sales to the Total Sales
*/
SELECT
    OrderID,
    ProductID,
    Sales,
    SUM(Sales) OVER() Tot_Sales,
    ROUND((CAST(Sales AS float) /SUM(Sales) OVER() *100),2) PercentageOfContribution 
FROM Sales.Orders;

/* ============================================================
   SQL WINDOW AGGREGATION | AVG
   Returns the average of values within a window
   ============================================================ */

/* TASK 6:
   - Find the Average Sales Across All Orders 
   - Find the Average Sales for Each Product
   - Additionally provide details such as OrderID, OrderDate
*/

SELECT
    OrderID,
    OrderDate,
    ProductID,
    Sales,
    AVG(Sales) OVER() AS Avg_Sales,
    AVG(Sales) OVER(PARTITION BY ProductID) AS Avg_SalesByProductID
FROM Sales.Orders;

/* TASK 7:
  - Find the Average Scores of Customers
  - Additionally , provide details such as CustomerID and LAstName

*/
SELECT
    CustomerID,
    LastName,
    Score,
    COALESCE(Score,0) AS Coalesce_Score,
    AVG(Score) OVER() AS AVG_Score_Customer,
    AVG(COALESCE(Score,0)) OVER() AS AvgScoreWithoutNull
FROM Sales.Customers;

/* TASK 8:
   Find all orders where Sales exceed the average Sales across all orders
                              OR
   Find all orders where Sales are higher than the average sales across orders.
*/
SELECT
    *
FROM
        (
        SELECT
            OrderID,
            ProductID,
            Sales,
            AVG(Sales) OVER() AS AVG_Sales
        FROM Sales.Orders
        )SUB_Query
WHERE Sales > AVG_Sales;

/* ============================================================
   SQL WINDOW AGGREGATION | MAX / MIN
   MIN : The function which returns the lowest value within a window.
   MAX : The function which return the highest value within a window.
   ============================================================ */

/* TASK 9:
   Find the Highest and Lowest Sales across all orders
*/
SELECT
    OrderID,
    ProductID,
    Sales,
    MAX(Sales) OVER() MAX_Sales,
    MIN(Sales) OVER() MIN_Sales
FROM Sales.Orders;

/* TASK 10:
   Find the Lowest Sales across all orders and by Product
*/
SELECT
    OrderID,
    ProductID,
    Sales,
    MAX(Sales) OVER(PARTITION BY ProductID) HighesttSalesByProduct,
    MIN(Sales) OVER(PARTITION BY ProductID) LowestSalesByProduct
FROM Sales.Orders;

/* TASK 11:
   Show the employees who have the highest salaries
   Additionally, provide details such as EmployeeID, FirstName, LastName.
*/
SELECT
    *
FROM
    (SELECT 
        EmployeeID,
        CONCAT(FirstName,' ' ,LastName) AS Employee_Name,
        ManagerID,
        Gender,
        Salary,
        MAX(Salary) OVER() HighestSalary
    FROM Sales.Employees) subQuery 
WHERE Salary = HighestSalary;

/* TASK 12:
   Find the deviation of each Sale from the minimum and maximum Sales
*/
SELECT
    OrderID,
    ProductID,
    Sales,
    MAX(Sales) OVER() HighesttSalesByProduct,
    MIN(Sales) OVER() LowestSalesByProduct,
    Sales - MIN(Sales) OVER() Deviation_From_Min,
    MAX(Sales) OVER() - Sales Deviation_From_Max
FROM Sales.Orders;

/* ============================================================
   ANALYTICAL USE CASE
   Use Case | ROLLING SUM & AVERAGE
   RUNNING & ROLLING TOTAL 
   They aggregate sequence of members, and 
   the aggregation is updated each time a new men=mber is added

   Difference b/w RUNNING TOTAL & ROLLING TOTAL
   
   -- RUNNING TOTAL

   Aggregate all values from the beginnning up to the current
   point without dropping off older data.

   -- ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
   =============================================================
   -- ROLLING TOTAL /SHIFING WINDOW 

   Aggregate all values within a fixed time window(e.g.30 days).
   As new data is added, the oldest data point will be dropped.
   
   -- ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
   ============================================================ */

/* TASK 13:
   Calculate the moving average of Sales for each Product over time
   including only the next order.
*/
SELECT
    OrderID,
    OrderDate,
    ProductID,
    Sales,
    AVG(Sales) OVER(PARTITION BY ProductID) AS AvgByProduct,
    AVG(Sales) OVER(PARTITION BY ProductID ORDER BY OrderDate) AS MovingAVG,
    AVG(Sales) OVER(PARTITION BY ProductID ORDER BY OrderDate Rows Between CURRENT ROW AND 1 FOLLOWING) AS RollingAVG
FROM Sales.Orders;

