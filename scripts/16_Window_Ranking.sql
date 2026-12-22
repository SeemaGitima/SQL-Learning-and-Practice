/* ==============================================================================
   SQL Window Ranking Functions
-------------------------------------------------------------------------------
   These functions allow you to rank and order rows within a result set 
   without the need for complex joins or subqueries. They enable you to assign 
   unique or non-unique rankings, group rows into buckets, and analyze data 
   distributions on ordered data.

SQL Ranking Functions are used to assign rankings or positions to rows based on a specified order.

    They can be divided into two categories:
    1. Top / Bottom Analysis

    These functions help us identify the position, rank, or group of records based on their values.
    *Function*	    *Simple Explanation*
    ROW_NUMBER()	Assigns a unique sequential number to each row.
    RANK()	        Assigns the same rank to tied values but skips the next rank.
    DENSE_RANK()	Assigns the same rank to tied values without skipping the next rank.
    NTILE(n)	    Divides rows into a specified number of approximately equal groups (buckets).
=================================================================================
*/

/* ============================================================
   SQL WINDOW RANKING | ROW_NUMBER, RANK, DENSE_RANK
   ============================================================ */
   /* RANK() : It handles ties. So that means if in ur data u have two or more 
               having the sames values they going to share the same ranking. 
               It leaves gaps in ranking.
    ================================================================= */
    /* DENSE_RANK() : It handles ties. So that means if in ur data u have two 
                      or more having the sames values they going to share the
                      same ranking. It doesn't leaves gaps in ranking. 
     ================================================================= */          
/* TASK 1:
   Rank Orders Based on Sales from Highest to Lowest
*/
SELECT 
    OrderID,
    ProductID,
    Sales,
    ROW_NUMBER() OVER(ORDER BY Sales DESC) AS SalesRank_Row,
    RANK() OVER(ORDER BY Sales DESC) AS SalesRank_Rank,
    DENSE_RANK() OVER(ORDER BY Sales DESC) AS SalesRank_Dense
FROM Sales.Orders;

/* TASK 2:
   Use Case | Top-N Analysis: Find the Highest Sale for Each Product
*/

SELECT
    *
FROM(
    SELECT
        OrderID,
        ProductID,
        Sales,
        ROW_NUMBER() OVER(PARTITION BY ProductID ORDER BY Sales DESC) AS RankByProduct
     FROM Sales.Orders)AS TopProductSales
WHERE RankByProduct =1;

/* TASK 3:
   Use Case | Bottom-N Analysis: Find the Lowest 2 Customers Based on Their Total Sales
*/

SELECT
*
FROM(
    SELECT 
        CustomerID,
        SUM(Sales) AS Total_Sales,
        ROW_NUMBER() OVER(ORDER BY SUM(Sales)) AS RankCUstomerSales
    FROM Sales.Orders
    GROUP BY CustomerID)Bottom_customer
WHERE RankCUstomerSales IN (1,2);

/* TASK 4:
   Use Case | Assign Unique IDs to the Rows of the 'Order Archive'
*/
SELECT
ROW_NUMBER() OVER(ORDER BY OrderID) AS UniqueIDs ,
*
FROM Sales.OrdersArchive;

/* TASK 5:
   Use Case | Identify Duplicates:
   Identify Duplicate Rows in 'Order Archive' and return a clean result without any duplicates
*/

SELECT
*
FROM(
    SELECT
    ROW_NUMBER() OVER(PARTITION BY OrderID ORDER BY CreationTime DESC) AS RN,
    * 
    FROM Sales.OrdersArchive) AS t
WHERE RN = 1;

-- SUMMARY :
--  ROW_NUMBER | Use Cases :
-- 1 Top-N Analysis
-- 2 Bottom-N Analysis
-- 3 Assign unique IDs
-- 4 Quality Checks: Identify Duplicates

/* ============================================================
   SQL WINDOW RANKING | NTILE

   Divides the rows into a specified number of approximately 
   equal groups (Buckets)

-- Bucket Size =  Number of Rows / Number of Buckets 

-- NTILE Use Case
-- Data Segmentation
    Divides a dataset into distincvr subsets based on certain 
    criteria.
-- Equalizing load processing
   ============================================================ */


/* TASK 6:
   Divide Orders into Groups Based on Sales
*/
 SELECT
   OrderID,
   ProductID,
   Sales,
   NTILE(1) OVER (ORDER BY Sales DESC) OneBucket,
   NTILE(2) OVER (ORDER BY Sales DESC) TwoBucket,
   NTILE(3) OVER (ORDER BY Sales DESC) ThreeBucket,
   NTILE(4) OVER (ORDER BY Sales DESC) FourBucket,
   NTILE(4) OVER (PARTITION BY  ProductID  ORDER BY Sales DESC) AS TwoBucketByProducts
   FROM Sales.Orders;

/* -- NTILE Use Case
=================================================================
*/

/* TASK 7:
   Segment all Orders into 3 Categories: High, Medium, and 
   Low Sales.
*/
SELECT
    *, 
    CASE WHEN BUCKETS = 1 THEN 'High'
         WHEN BUCKETS = 2 THEN 'Medium'
         WHEN BUCKETS = 3 THEN 'Low'
END SalesSegmentations
FROM (
SELECT
    OrderID,
    Sales,
    NTILE(3) OVER(ORDER BY SALES DESC) AS BUCKETS
FROM Sales.Orders) t;

/* -- Equalizing load processing
============================================================== */
/* 
   In Order to export the data,
   divide the orders into 2 groups.

   TASK 8:
   Divide Orders into Groups for Processing
*/

   SELECT
        NTILE(5) OVER(ORDER BY OrderID) AS Buckets,
        *
   FROM Sales.Orders;

/* ============================================================
   SQL WINDOW RANKING | CUME_DIST
   
** PERCENTILE BASED RANKING

   Cumulative Distribution calcules the distribution of data 
   points within a window.

   CUME_DIST = Position Nr/ Num of Rows

** PERCENT RANK
   Calculates the relative poistion of each row .

   PERCENT_RANK = Position Nr-1/ Num of Rows -1
   ============================================================ */

/* TASK 9:
   Find Products that Fall Within the Highest 40% of the Prices
*/
SELECT
* ,
CONCAT(DistRank * 100, '%') DistRankPerc
FROM (
SELECT
    Product,
    Price,
    PERCENT_RANK() OVER(ORDER BY Price DESC) AS DistRank
FROM Sales.Products) AS t
WHERE DistRank <= 0.4;

