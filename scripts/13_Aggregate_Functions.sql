--CHAPTER - 8 AGGREGATION & ANALYTICAL FUNCTIONS
/* ============================================================================== 
   SQL Aggregate Functions
-------------------------------------------------------------------------------
   This document provides an overview of SQL aggregate functions, which allow 
   performing calculations on multiple rows of data to generate summary results.

   Table of Contents:
     1. Basic Aggregate Functions
        - COUNT
        - SUM
        - AVG
        - MAX
        - MIN
     2. Grouped Aggregations
        - GROUP BY
=================================================================================
*/

/* ============================================================================== 
   BASIC AGGREGATE FUNCTIONS
=============================================================================== */
-- Find the total number of customers
SELECT 
COUNT(*) AS Tot_Customers
FROM customers;
-- Find the total number of Orders
SELECT
COUNT(*) AS Tot_num_Orders 
FROM Orders;
-- Find the total sales of all Orders
SELECT
SUM(sales) AS Tot_Sales
FROM Orders;
-- Find the average sales of all Orders
SELECT
AVG(sales) AS AVG_sales 
FROM Orders;
-- Find the highest sales of all Orders
SELECT
MAX(sales) AS Highest_Sales
FROM orders;
-- Find the lowest sales among customers
SELECT
MIN(sales) AS lowest_sales
FROM orders;

--Calculate the total number of records,total sales, average sales, 
--highest sales, and lowest sales for each Order ID.
SELECT
COUNT(*) AS Tot_num_Orders,
SUM(sales) AS Tot_Sales,
AVG(sales) AS AVG_sales,
MAX(sales) AS Highest_Sales,
MIN(sales) AS lowest_sales
FROM orders 
GROUP BY order_id;

/* ============================================================================== 
Analyze the scores in customers table
 ============================================================================== */ 
-- Find the total number of customers
SELECT 
COUNT(*) AS total_customers
FROM customers

-- Find the total sales of all orders
SELECT 
SUM(sales) AS total_sales
FROM orders

-- Find the average sales of all orders
SELECT 
AVG(sales) AS avg_sales
FROM orders

-- Find the highest score among customers
SELECT 
MAX(score) AS max_score
FROM customers

-- Find the lowest score among customers
SELECT 
MIN(score) AS min_score
FROM customers
