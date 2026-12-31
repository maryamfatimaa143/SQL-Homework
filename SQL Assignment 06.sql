-- ============================================================
--  HOMEWORK: Indexes & Stored Procedures
--  Topic   : SQL Indexes + Stored Procedures
--  Level   : Beginner to Intermediate
-- ============================================================


-- ============================================================
--  PART A: INDEXES
-- ============================================================

-- Q1.
-- Write a query to create a non-clustered index on the
-- last_name column of sales.customers.
-- Then write a SELECT statement that would benefit from it.
-- Hint: Think about which queries filter by last name.
-- ANSWER:
CREATE NONCLUSTERED INDEX IX_Customers_LastName
ON sales.customers(last_name);

SELECT *
FROM sales.customers
WHERE last_name = 'Smith';

-- Q2.
-- Create a composite index on sales.orders using
-- customer_id and order_date.
-- Write a query that filters on both columns and benefits
-- from this index.
-- Hint: Composite indexes work best when you filter on both columns.
-- ANSWER:
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_OrderDate
ON sales.orders(customer_id, order_date);

SELECT *
FROM sales.orders
WHERE customer_id = 5
AND order_date = '2026-12-31';



-- Q3.
-- A teammate suggests adding a unique index on
-- sales.customers(phone_number).
-- What could go wrong with this?
-- What assumption must be true for this to be safe?
-- Hint: Think about duplicate or missing (NULL) values.
-- ANSWER:
 A unique index will fail if duplicate phone numbers already exist.
 It also allows only one NULL value in a standard SQL Server unique
 index on a single column.
 This is safe only if every non-NULL phone number is unique
 and the column's NULL handling meets the application's requirements.

-- Q4.
-- Look at the columns below from a sales.orders table.
-- Decide which columns SHOULD have an index and which should NOT.
-- Explain your reasoning for each as a comment.

--ANSWER:
--   order_id     (Primary Key)
--   status       (only 3 values: Pending, Shipped, Delivered)
--   customer_id  (Foreign Key)
--   notes        (free text, rarely searched)

-- order_id:
-- SHOULD have an index because it is a Primary Key.
-- SQL Server automatically creates a unique index for a Primary Key
-- unless a different implementation is specified.

-- status:
-- SHOULD NOT have a separate index because it has only 3 distinct values.
-- An index on a column with very few distinct values may not be useful.

-- customer_id:
-- SHOULD have an index because it is used to find orders
-- belonging to a particular customer and in JOIN operations.
-- A Foreign Key does not automatically create an index.

-- notes:
-- SHOULD NOT have a regular index because it contains free text
-- and is rarely searched.



-- Q5.
-- Write the command to check existing indexes on production.products.
-- Then describe (as a comment) what the output columns tell you.
-- Hint: Use sp_helpindex.

-- ANSWER:
EXEC sp_helpindex 'production.products';

-- index_name: Displays the name of the index.
-- index_description: Shows the type and properties of the index,
-- such as clustered, nonclustered, or unique.
-- index_keys: Shows the column or columns on which the index is created.


-- ============================================================
--  PART B: STORED PROCEDURES
-- ============================================================

-- Q6.
-- Create a stored procedure called sp_GetCustomerOrders
-- that accepts a @CustomerID parameter and returns all orders
-- for that customer showing: order_id, order_date, order_status.
-- Test it using EXEC after you create it.

-- ANSWER:
CREATE PROCEDURE sp_GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    SELECT
        order_id,
        order_date,
        order_status
    FROM sales.orders
    WHERE customer_id = @CustomerID;
END;

-- Test the procedure
EXEC sp_GetCustomerOrders @CustomerID = 5;



-- Q7.
-- Modify sp_GetCustomerOrders from Q6 so that if no orders
-- are found for the given customer, it returns the message:
-- 'No orders found for this customer'
-- Hint: Use IF EXISTS or check @@ROWCOUNT.

-- ANSWER:
ALTER PROCEDURE sp_GetCustomerOrders
    @CustomerID INT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM sales.orders
        WHERE customer_id = @CustomerID
    )
    BEGIN
        SELECT
            order_id,
            order_date,
            order_status
        FROM sales.orders
        WHERE customer_id = @CustomerID;
    END
    ELSE
    BEGIN
        PRINT 'No orders found for this customer';
    END
END;

-- Test the procedure
EXEC sp_GetCustomerOrders @CustomerID = 9999;


-- Q8.
-- Create a stored procedure sp_ProductsByCategory that accepts:
--   @CategoryID  INT
--   @MaxPrice    DECIMAL(10,2)  with a default value of 9999
-- It should return all matching products ordered by price (low to high).
-- Hint: Use a default parameter value like you saw with @threshold.

-- ANSWER:
CREATE PROCEDURE sp_ProductsByCategory
    @CategoryID INT,
    @MaxPrice DECIMAL(10,2) = 9999
AS
BEGIN
    SELECT *
    FROM production.products
    WHERE category_id = @CategoryID
    AND list_price <= @MaxPrice
    ORDER BY list_price ASC;
END;

-- Test using both parameters
EXEC sp_ProductsByCategory
    @CategoryID = 1,
    @MaxPrice = 500;

-- Test using the default price
EXEC sp_ProductsByCategory
    @CategoryID = 1;

-- ============================================================
--  PART C: MIXED / THINK QUESTIONS
-- ============================================================

-- Q9.
-- You have a sales.orders table with 2 million rows.
-- A stored procedure filters by store_id and order_date.
-- It runs very slowly.
-- What TWO things would you do to fix it, and why?
-- Hint: Think about both indexes and procedure logic.

-- ANSWER:
-- 1. Create a composite index on store_id and order_date.
-- This helps SQL Server find matching records faster
-- without scanning the entire table.

CREATE NONCLUSTERED INDEX IX_Orders_StoreID_OrderDate
ON sales.orders(store_id, order_date);

-- 2. Optimize the stored procedure.
-- Avoid SELECT *, retrieve only required columns,
-- and use appropriate WHERE conditions.
-- This reduces unnecessary data retrieval and processing.


-- Q10.
-- A junior developer creates indexes on EVERY column of a table
-- to "make everything faster".
-- Write a short explanation (3-5 sentences) of why this is
-- actually a bad idea.
-- Hint: Think about how INSERT, UPDATE, and DELETE are affected.

-- ANSWER:
-- Creating indexes on every column is a bad idea because
-- indexes require additional storage space.
-- INSERT operations become slower because SQL Server must
-- update all the related indexes.
-- UPDATE operations also become slower when indexed columns change.
-- DELETE operations require SQL Server to remove entries from indexes.
-- Therefore, indexes should only be created on columns
-- that are frequently used in searches, joins, and sorting.


-- ============================================================
--  END OF HOMEWORK
-- ============================================================