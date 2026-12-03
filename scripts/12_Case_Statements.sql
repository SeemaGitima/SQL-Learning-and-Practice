/* ==============================================================================
   SQL CASE Statement

   Main purpose is Data Transformation 
   Derive new information
   - create new columns based on existing data
-------------------------------------------------------------------------------
   This script demonstrates various use cases of the SQL CASE statement, including
   data categorization, mapping, quick form syntax, handling nulls, and conditional 
   aggregation.
   
   Table of Contents:
     1. Categorize Data
     2. Mapping
     3. Quick Form of Case Statement
     4. Handling Nulls
     5. Conditional Aggregation
=================================================================================
    USE CASE: CATEGORIZE DATA
===============================================================================*/

/* TASK 1: 
   Create a report showing total sales for each category:
	   - High: Sales over 50
	   - Medium: Sales between 20 and 50
	   - Low: Sales 20 or less
   The results are sorted from highest to lowest total sales.
*/
SELECT
Category, 
SUM(Sales) AS Tot_Sales
FROM
    (SELECT
OrderID,
ProductID,
Sales,
CASE 
    WHEN Sales > 50 THEN 'HIGH'
    WHEN Sales > 20 THEN 'MEDIUM'
    ELSE 'LOW'
END AS Category
FROM
Sales.Orders) AS t
GROUP BY Category
ORDER BY Tot_Sales DESC

/* ==============================================================================
   USE CASE: MAPPING
   Transform the values from one form to another
===============================================================================*/
/*==========================================================
Retrive employee details with gender displayed as full
text.
==========================================================*/
SELECT
EmployeeID,
FirstName,
LastName,
Gender,
CASE
    WHEN Gender = 'F' THEN 'FEMALE'
    WHEN Gender = 'M' THEN 'MALE'
    ELSE 'NOT AVAILABLE'
END AS GenderFullText
FROM Sales.Employees

/* TASK 2: 
   Retrieve customer details with abbreviated country codes 
*/
SELECT
CustomerID,
FirstName,
LastName,
CASE
    WHEN Country = 'Germany' THEN 'DE'
    WHEN Country = 'USA' THEN 'US'
    ELSE 'n/a'
END AS Country_Abbr
FROM Sales.Customers

/* ==============================================================================
   QUICK FORM SYNTAX
===============================================================================*/

/* TASK 3: 
   Retrieve customer details with abbreviated country codes using quick form 
*/

*/
SELECT
    CustomerID,
    FirstName,
    LastName,
    Country,
    CASE 
        WHEN Country = 'Germany' THEN 'DE'
        WHEN Country = 'USA'     THEN 'US'
        ELSE 'n/a'
    END AS CountryAbbr1,
    CASE Country
        WHEN 'Germany' THEN 'DE'
        WHEN 'USA'     THEN 'US'
        ELSE 'n/a'
    END AS CountryAbbr2
FROM Sales.Customers;

/* ==============================================================================
   HANDLING NULLS
=================================================================================
 TASK 4: 
   Calculate the average score of customers, treating NULL as 0,
   and provide CustomerID and LastName details.
*/

SELECT
CustomerID,
FirstName,
LastName,
Score,
CASE 
    WHEN Score IS NULL THEN 0
    ELSE Score
END ScoreClean,

AVG(CASE 
    WHEN Score IS NULL THEN 0
    ELSE Score
    END) OVER() AVGScoreClean,

AVG(SCORE) OVER() AVG_Score_Previous
FROM 
Sales.Customers;
/* ==============================================================================
   CONDITIONAL AGGREGATION
   Apply aggregate functios only on subsets of data that fulfill certain conditions.
===============================================================================*/

/* TASK 5: 
   Count how many orders each customer made with sales greater than 30 

*/
SELECT
CustomerID,
SUM(CASE
    WHEN Sales >30 THEN 1
    ELSE 0
END) AS Tot_Order_HighSales
FROM
Sales.Orders
GROUP BY CustomerID;

/* SUMMARY:
   Evaluates a list of conditions and returns a value
   when the first condition is met.

   RULE:
   The data types of all results must be compatible.

   USE CASES:
   Derive New Information
      -- Categorize Data
      -- Data Mapping
      -- Quick Form of CASE Statement (Simple CASE)
      -- Handling NULLs
      -- Conditional Aggregation
*/
