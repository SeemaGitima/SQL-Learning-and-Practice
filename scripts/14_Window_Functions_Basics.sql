/* =====================================================================================
   
   SQL Window Functions

--WINDOW FUNCTIONS
--Perform calculations (e.g. aggregation) on a specific subset of data, without
--losing the level of details of rows.

   SQL window functions enable advanced calculations across sets of rows 
   related to the current row without resorting to complex subqueries or joins.
   This script demonstrates the fundamentals and key clauses of window functions,
   including the OVER, PARTITION, ORDER, and FRAME clauses, as well as common rules 
   and a GROUP BY use case.
=======================================================================================
*/
/* ====================================================================================

   Types of Window Functions :

SQL Window Functions are broadly classified into three categories:
A. Aggregate Window Functions
These functions perform calculations on a set of rows and return an aggregated value for each row.
   Function	     Description
   COUNT()	     Counts the number of rows
   SUM()	     Calculates the total sum
   AVG()	     Calculates the average value
   MAX()	     Returns the maximum value
   MIN()	     Returns the minimum value
------------------------------------------------------------------------------------------
B. Ranking Window Functions
These functions assign ranks or positions to rows based on a specified order.
    Function	    Description
    ROW_NUMBER()	Assigns a unique sequential number to each row
    RANK()	        Assigns ranks, leaving gaps when ties occur
    DENSE_RANK()	Assigns ranks without leaving gaps when ties occur
    CUME_DIST()	    Calculates the cumulative distribution of a value
    PERCENT_RANK()	Calculates the relative rank of a row as a percentage
    NTILE(n)	    Divides rows into a specified number of approximately equal groups (buckets)
------------------------------------------------------------------------------------------
C. Value (Analytical) Window Functions
These functions access values from other rows within the same window without requiring a self-join.
    Function	    Description
    LEAD()	        Accesses a value from the next row
    LAG()	        Accesses a value from the previous row
    FIRST_VALUE()	Returns the first value in the window
    LAST_VALUE()	Returns the last value in the window
------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------
   Table of Contents:
     1. SQL Window Basics
     2. SQL Window OVER Clause
     3. SQL Window PARTITION Clause
     4. SQL Window ORDER Clause
     5. SQL Window FRAME Clause
     6. SQL Window Rules
     7. SQL Window with GROUP BY
=========================================================================================
*/
/* ======================================================================================
       GROUP BY Vs WINDOW
========================================================================================*/
/* 
-- GROUP BY returns a single row for each group (Change the granularity)
-- Have only aggregate functions.
-- Uses for SImple Analysis.
                   WHERE AS
-- WINDOW Returns a result for each row. (The granularity stays the same.)
-- Have Rank funtions, Value(Analytics Functions)
-- Uses for Advanced Data Analysis
=================================================================================
-- WHy we need WINDOW FUNCTIONS?

-- Why GROUP BY IS NOT ENOUGH?

=================================================================================
*/
/* ==============================================================================
   SQL WINDOW FUNCTIONS | BASICS
===============================================================================*/

/* TASK 1: 
   Calculate the Total Sales Across All Orders 
*/
SELECT
SUM(sales) AS TOT_SAles
FROM Sales.Orders;
/* TASK 2: 
   Calculate the Total Sales for Each Product 
*/
SELECT
    ProductID,
    SUM(sales) AS TOT_SAles
FROM Sales.Orders
GROUP BY ProductID;

/* ==============================================================================
   SQL WINDOW FUNCTIONS | OVER CLAUSE
   
   Tells SQL that the function used is a window function
   It defines a window or subset of data.

   || PARTITION BY ||

   Divides the result set into partitions(Windows)
===============================================================================*/



/*=====================================================================================
--Syntax of SQL WINDOW FUnctions : 
--Window funtion => Parition function => Order function => Frame Clause
--AVG(Sales) OVER(PARTITION BY Category ORDER BY OrderDate ROWS UNBOUNDED PRECEDING)
===============================================================================*/
/* Task 2:

Find the total sales across all orders
Additionally provide details such order ID, order date 
*/
SELECT
    OrderID,
    OrderDate,
    SUM(Sales) OVER() AS TOT_SAles
FROM Sales.Orders;

/* TASK 3: 
   Find the total sales for each product,
   additionally providing details such as OrderID and OrderDate 
*/
SELECT
    OrderID,
    OrderDate,
    ProductID,    
    SUM(sales) OVER(PARTITION BY ProductID) AS Tot_salesBY_Products
FROM Sales.Orders

/* ======================================================================================
      MULTIPLE AGGREATION ON MULTIPLE LEVELS 
========================================================================================*/
/* TASK 4: 

   Find the total sales across all orders, 
   FInd the total sales for each product,
   additionally providing details such as OrderID and OrderDate 
*/
SELECT
        OrderID,
        OrderDate,
        ProductID,
        Sales,
        SUM(Sales) OVER() AS TOT_Sales,
        SUM(Sales) OVER(PARTITION BY ProductID) AS TOT_Sales_By_Products
FROM Sales.Orders;


/* TASK 5: 

   Find the total sales across all orders, for each product,
   and for each combination of product and order status,
   additionally providing details such as OrderID and OrderDate 
*/
SELECT
        OrderID,
        OrderDate,
        ProductID,
        OrderStatus,
        Sales,
        SUM(Sales) OVER() AS TOT_Sales,
        SUM(Sales) OVER(PARTITION BY ProductID) AS TOT_Sales_By_Products,
        SUM(Sales) OVER(PARTITION BY ProductID , OrderStatus) AS Sales_By_Products_AND_Status
FROM Sales.Orders;

/* ==============================================================================
   SQL WINDOW FUNCTIONS | ORDER CLAUSE

   Sort the data within a window (Ascending | Descending)
===============================================================================*/

/* TASK 6: 
   Rank each order by Sales from highest to lowest */ 

   SELECT
        OrderID,
        OrderDate,
        Sales,
        RANK() OVER(ORDER BY Sales DESC) RANK_Sales
   FROM Sales.Orders;

   /* ==============================================================================
   SQL WINDOW FUNCTIONS | FRAME CLAUSE

   Defines a subset of rows within each window
   that is relevant for the calculation. 
   ROWS UNBOUNDED PRECEDING

   Rules :
   Frame Clause can only be used together with order by clause.
   Lower Value must be Before the higher value.

   Frame clause	                  Meaning
    1 PRECEDING	                  1 previous row
    2 PRECEDING	                  2 previous rows
    CURRENT ROW	                  Current row
    1 FOLLOWING	                  1 next row
    2 FOLLOWING	                  2 next rows
    UNBOUNDED                     PRECEDING	First row
    UNBOUNDED                     FOLLOWING	Last row
=====================================================================================*/

/* TASK 7: 
   Calculate Total Sales by Order Status for current and next two orders 
*/
   SELECT
        OrderID,
        OrderDate,
        OrderStatus,
        Sales,
        SUM(Sales) OVER(PARTITION BY OrderStatus ORDER BY OrderDate
        ROWS BETWEEN CURRENT ROW AND 2 FOLLOWING) TOT_SALES
   FROM Sales.Orders

/* COMPACT FRAME : For only PROCEDING, the CURRENT ROW  can skipped

NORMAL FORM : ROWS BETWEEN CURRENT ROW AND 2 FOLLOWING 
SHORT FROM : ROWS 2 FOLLOWING
*/

   SELECT
        OrderID,
        OrderDate,
        OrderStatus,
        Sales,
        SUM(Sales) OVER(PARTITION BY OrderStatus ORDER BY OrderDate
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW ) TOT_SALES
   FROM Sales.Orders
   /*========================================OR==========================================*/
      SELECT
        OrderID,
        OrderDate,
        OrderStatus,
        Sales,
        SUM(Sales) OVER(PARTITION BY OrderStatus ORDER BY OrderDate
        ROWS  2 PRECEDING ) TOT_SALES
   FROM Sales.Orders

   SELECT
        OrderID,
        OrderDate,
        OrderStatus,
        Sales,
        SUM(Sales) OVER(PARTITION BY OrderStatus ORDER BY OrderDate
        ROWS  UNBOUNDED PRECEDING ) TOT_SALES
   FROM Sales.Orders

   /* TASK 9: 
   Calculate Total Sales by Order Status from previous two orders only 
*/

SELECT 
       OrderID,
       OrderDate,
       OrderStatus,
       Sales,
       SUM(Sales) OVER(Partition by OrderStatus
       ORDER BY OrderDate
       ROWS 2 PRECEDING) TOT_Sales
FROM Sales.Orders

/* TASK 10: 
   Calculate cumulative Total Sales by Order Status up to the current order 
*/

SELECT
        OrderID,
        OrderDate,
        ProductID,
        Sales,
        SUM(Sales) OVER(PARTITION BY OrderStatus
        ORDER BY OrderDate
        ROWS UNBOUNDED PRECEDING ) Tot_Sales
FROM Sales.Orders