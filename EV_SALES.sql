USE EV_Sales_;
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 1: Check the raw data.

SELECT *
FROM EV_Sales_Raw;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 2: Check the number of rows.

SELECT COUNT(*) AS Total_Rows
FROM EV_Sales_Raw;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 3: Check the columns and data types.

SELECT 
 COLUMN_NAME,
 DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'EV_Sales_Raw';

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 4: Check NULL values.


SELECT *
FROM EV_Sales_Raw
WHERE EV_Sales_Quantity IS NULL;

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---Step 5: Check duplicate rows.

    SELECT 
    State,
    Vehicle_Category,
    Vehicle_Type,
    EV_Sales_Quantity,
    COUNT(*) AS Duplicate_Count
FROM EV_Sales_Raw
GROUP BY 
    State,

    Vehicle_Category,
    Vehicle_Type,
    EV_Sales_Quantity
HAVING COUNT(*) > 1;






---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 6: Check State values.

SELECT DISTINCT State
FROM EV_Sales_Raw
ORDER BY State;


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 7: Check Vehicle Category.

SELECT DISTINCT Vehicle_Category
FROM EV_Sales_Raw
ORDER BY Vehicle_Category;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---Step 8: Check Vehicle Type.

SELECT DISTINCT Vehicle_Type
FROM EV_Sales_Raw
ORDER BY Vehicle_Type;

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 9: Check invalid sales quantities.

SELECT *
FROM EV_Sales_Raw
WHERE EV_Sales_Quantity < 0;

SELECT 
    MIN(EV_Sales_Quantity) AS Minimum_Sales,
    MAX(EV_Sales_Quantity) AS Maximum_Sales
FROM EV_Sales_Raw;

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 10: Check for blank text values

SELECT *
FROM EV_Sales_Raw
WHERE LTRIM(RTRIM(State)) = ''
   OR LTRIM(RTRIM(Vehicle_Category)) = ''
   OR LTRIM(RTRIM(Vehicle_Type)) = '';


   ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
   --Step 11: Create the cleaned table.

SELECT *
INTO EV_Sales_Cleaned
FROM EV_Sales_Raw;

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 12: Clean spaces.


UPDATE EV_Sales_Cleaned
SET State = LTRIM(RTRIM(State)),
    Vehicle_Category = LTRIM(RTRIM(Vehicle_Category)),
    Vehicle_Type = LTRIM(RTRIM(Vehicle_Type));

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--Step 13: Verify the cleaned data.

SELECT *
FROM EV_Sales_Cleaned;


SELECT COUNT(*) AS Cleaned_Rows
FROM EV_Sales_Cleaned
;

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--step 14 : remove duplicate rows.


SELECT 
    State,
    Vehicle_Category,
    Vehicle_Type,
    EV_Sales_Quantity,
    COUNT(*) AS Duplicate_Count
FROM EV_Sales_Cleaned
GROUP BY 
    State,
    Vehicle_Category,
    Vehicle_Type,
    EV_Sales_Quantity
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----Step 15: Check the columns and data types after data cleaning.


SELECT 
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'EV_Sales_Cleaned'
ORDER BY ORDINAL_POSITION;


-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----Step 15: Add a new column Row_ID to the EV_Sales_Cleaned table to uniquely identify each row.

ALTER TABLE EV_Sales_Cleaned
ADD Row_ID INT IDENTITY(1,1);


-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------Step 16:identify duplicates removing the duplicates .

WITH DuplicateCheck AS
(
    SELECT
        Row_ID,
        ROW_NUMBER() OVER (
            PARTITION BY
                State,
                Vehicle_Category,
                Vehicle_Type,
                EV_Sales_Quantity
            ORDER BY Row_ID
        ) AS rn
    FROM EV_Sales_Cleaned
)
DELETE FROM DuplicateCheck
WHERE rn > 1;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--step 17: Check total rows.


SELECT COUNT(*) AS Total_Rows
FROM EV_Sales_Cleaned;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--step 18: check NULL values in the cleaned table.


SELECT COUNT(*) AS Invalid_Rows
FROM EV_Sales_Cleaned
WHERE State IS NULL
   OR Vehicle_Category IS NULL
   OR Vehicle_Type IS NULL;
   ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
   --step 19 : Total EV Sales.

   SELECT 
    SUM(EV_Sales_Quantity) AS Total_EV_Sales
FROM EV_Sales_Cleaned;

-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--step 20 : Average EV Sales.

SELECT 
    AVG(CAST(EV_Sales_Quantity AS DECIMAL(18,2))) AS Average_EV_Sales
FROM EV_Sales_Cleaned;
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--step 21 : Sales by State.

SELECT
    State,
    SUM(EV_Sales_Quantity) AS Total_Sales
FROM EV_Sales_Cleaned
GROUP BY State
ORDER BY Total_Sales DESC;

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--step 22 : Sales by Vehicle Category.

SELECT
    Vehicle_Category,
    SUM(EV_Sales_Quantity) AS Total_Sales
FROM EV_Sales_Cleaned
GROUP BY Vehicle_Category
ORDER BY Total_Sales DESC;


------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--step 23 : Sales by Vehicle Type.

SELECT
    Vehicle_Type,
    SUM(EV_Sales_Quantity) AS Total_Sales
FROM EV_Sales_Cleaned
GROUP BY Vehicle_Type
ORDER BY Total_Sales DESC;


--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--step 24: Top 5 States.

SELECT TOP 5
    State,
    SUM(EV_Sales_Quantity) AS Total_Sales
FROM EV_Sales_Cleaned
GROUP BY State
ORDER BY Total_Sales DESC;