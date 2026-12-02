
USE PublicationOrgDB

SELECT * FROM DBO.[Publication Organization]

-- Check total columns
SELECT COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Publication Organization'
AND TABLE_SCHEMA = 'dbo';

-- Preview first 20 records
SELECT TOP 20 * 
FROM DBO.[Publication Organization]

-- Check Domestic vs International records
SELECT
	MarketType,
	COUNT(*) AS Total_Records
FROM DBO.[Publication Organization]
GROUP BY MarketType

-- Check NULL values
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN OrderDate IS NULL THEN 1 ELSE 0 END) AS Null_OrderDate,
    SUM(CASE WHEN PublicationTitle IS NULL THEN 1 ELSE 0 END) AS Null_Title,
    SUM(CASE WHEN PublisherName IS NULL THEN 1 ELSE 0 END) AS Null_Publisher,
    SUM(CASE WHEN CustomerCountry IS NULL THEN 1 ELSE 0 END) AS Null_Country
FROM dbo.[Publication Organization]

-- Total Number of Columns
SELECT
    COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Publication Organization';

-- Unique Countries
SELECT DISTINCT
    CustomerCountry
FROM dbo.[Publication Organization]
ORDER BY CustomerCountry;

-- Unique Publication Categories
SELECT DISTINCT
    PublicationCategory
FROM dbo.[Publication Organization];

-- Total Publications
SELECT
    COUNT(DISTINCT PublicationID) AS Total_Publications
FROM DBO.[Publication Organization]

-- Total Publishers
SELECT
    COUNT(DISTINCT PublisherName) AS Total_Publishers
FROM dbo.[Publication Organization]

-- Total Customers
SELECT
    COUNT(DISTINCT CustomerID) AS Total_Customers
FROM dbo.[Publication Organization]

-- Total Revenue
SELECT
    SUM(NetOrderAmount) AS Total_Revenue
FROM dbo.[Publication Organization]

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Publication Organization'
AND COLUMN_NAME = 'NetOrderAmount';

-- Correct Revenue Query

SELECT
    SUM(TRY_CONVERT(DECIMAL(18,2), NetOrderAmount))
        AS Total_Revenue
FROM dbo.[Publication Organization];

-- Check invalid records
SELECT
    NetOrderAmount
FROM dbo.[Publication Organization]
WHERE NULLIF(LTRIM(RTRIM(NetOrderAmount)), '') IS NOT NULL
AND TRY_CONVERT(DECIMAL(18,2), NetOrderAmount) IS NULL;

-- Permanent solution – Correct data type
ALTER TABLE dbo.[Publication Organization]
ALTER COLUMN NetOrderAmount DECIMAL(18,2);

SELECT
    SUM(NetOrderAmount) AS Total_Revenue,
    AVG(NetOrderAmount) AS Average_Order_Value,
    MIN(NetOrderAmount) AS Minimum_Order_Value,
    MAX(NetOrderAmount) AS Maximum_Order_Value
FROM dbo.[Publication Organization];

-----------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------

CREATE OR ALTER VIEW dbo.vw_Publication_Clean
AS
SELECT
    *,
    TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(EditionNumber)), '')) AS EditionNumber_Clean,
    TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(Quantity)), '')) AS Quantity_Clean,

    TRY_CONVERT(DECIMAL(18,2), NULLIF(LTRIM(RTRIM(UnitPrice)), '')) AS UnitPrice_Clean,
    TRY_CONVERT(DECIMAL(18,2), NULLIF(LTRIM(RTRIM(DiscountPercent)), '')) AS DiscountPercent_Clean,
    TRY_CONVERT(DECIMAL(18,2), NULLIF(LTRIM(RTRIM(GrossAmount)), '')) AS GrossAmount_Clean,
    TRY_CONVERT(DECIMAL(18,2), NULLIF(LTRIM(RTRIM(DiscountAmount)), '')) AS DiscountAmount_Clean,
    TRY_CONVERT(DECIMAL(18,2), NULLIF(LTRIM(RTRIM(TaxPercent)), '')) AS TaxPercent_Clean,
    TRY_CONVERT(DECIMAL(18,2), NULLIF(LTRIM(RTRIM(TaxAmount)), '')) AS TaxAmount_Clean,
    TRY_CONVERT(DECIMAL(18,2), NULLIF(LTRIM(RTRIM(ShippingAmount)), '')) AS ShippingAmount_Clean,
    TRY_CONVERT(DECIMAL(18,2), NULLIF(LTRIM(RTRIM(NetOrderAmount)), '')) AS NetOrderAmount_Clean,

    COALESCE(
        TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(OrderDate)), ''), 23),
        TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(OrderDate)), ''))
    ) AS OrderDate_Clean,

    COALESCE(
        TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(PublicationDate)), ''), 23),
        TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(PublicationDate)), ''))
    ) AS PublicationDate_Clean,

    COALESCE(
        TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(DeliveryDate)), ''), 23),
        TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(DeliveryDate)), ''))
    ) AS DeliveryDate_Clean

FROM dbo.[Publication Organization];
GO


SELECT TOP 10
    OrderID,
    OrderDate_Clean,
    Quantity_Clean,
    UnitPrice_Clean,
    NetOrderAmount_Clean,
    Currency
FROM dbo.vw_Publication_Clean;

SELECT *
FROM dbo.vw_Publication_Clean

SELECT TOP 10 *
FROM dbo.vw_Publication_Clean;

SELECT COUNT(*) AS Total_Records
FROM dbo.vw_Publication_Clean

-- Unique publication categories
SELECT DISTINCT PublicationCategory
FROM dbo.vw_Publication_Clean
ORDER BY PublicationCategory

-- Total unique customers
SELECT COUNT(DISTINCT PublicationID) AS Total_Publications
FROM dbo.vw_Publication_Clean

-- Revenue by currency
SELECT Currency,
       SUM(NetOrderAmount_Clean) AS Revenue
FROM dbo.vw_Publication_Clean
GROUP BY Currency
ORDER BY Revenue DESC

-- Total quantity sold
SELECT SUM(Quantity_Clean) AS Total_Quantity_Sold
FROM dbo.vw_Publication_Clean

-- Average unit price by currency
SELECT Currency,
       AVG(UnitPrice_Clean) AS Average_Unit_Price
FROM dbo.vw_Publication_Clean
GROUP BY Currency

-- Minimum and maximum unit price by currency
SELECT Currency,
       MIN(UnitPrice_Clean) AS Minimum_Price,
       MAX(UnitPrice_Clean) AS Maximum_Price
FROM dbo.vw_Publication_Clean
GROUP BY Currency

-- Order status summary
SELECT OrderStatus,
       COUNT(*) AS Total_Orders
FROM dbo.vw_Publication_Clean
GROUP BY OrderStatus
ORDER BY Total_Orders DESC

-- Payment status summary
SELECT PaymentStatus,
       COUNT(*) AS Total_Records
FROM dbo.vw_Publication_Clean
GROUP BY PaymentStatus

-- Cutomer type summary
SELECT CustomerType,
       COUNT(DISTINCT CustomerID) AS Total_Customers
FROM dbo.vw_Publication_Clean
GROUP BY CustomerType

-- Market type summary
SELECT MarketType,
       COUNT(*) AS Total_Records,
       SUM(Quantity_Clean) AS Total_Quantity
FROM dbo.vw_Publication_Clean
GROUP BY MarketType


-- Intermediate SQL Queries (16–30)

-- Revenue by customer country and currency
SELECT CustomerCountry, Currency,
       SUM(NetOrderAmount_Clean) AS Total_Revenue
FROM dbo.vw_Publication_Clean
GROUP BY CustomerCountry, Currency
ORDER BY CustomerCountry, Total_Revenue DESC

-- Domestic vs International market
SELECT MarketType, Currency,
       COUNT(*) AS Total_Orders,
       SUM(Quantity_Clean) AS Total_Quantity,
       SUM(NetOrderAmount_Clean) AS Revenue
FROM dbo.vw_Publication_Clean
GROUP BY MarketType, Currency

-- Category-wise revenue
SELECT PublicationCategory, Currency,
       SUM(NetOrderAmount_Clean) AS Revenue
FROM dbo.vw_Publication_Clean
GROUP BY PublicationCategory, Currency
ORDER BY Revenue DESC

-- Publisher-wise revenue
SELECT PublisherName, Currency,
       SUM(NetOrderAmount_Clean) AS Revenue
FROM dbo.vw_Publication_Clean
GROUP BY PublisherName, Currency
ORDER BY Revenue DESC

--  Monthly revenue
SELECT YEAR(OrderDate_Clean) AS Order_Year,
       MONTH(OrderDate_Clean) AS Order_Month,
       Currency,
       SUM(NetOrderAmount_Clean) AS Monthly_Revenue
FROM dbo.vw_Publication_Clean
WHERE OrderDate_Clean IS NOT NULL
GROUP BY YEAR(OrderDate_Clean), MONTH(OrderDate_Clean), Currency
ORDER BY Order_Year, Order_Month

-- Top 10 publications by revenue
SELECT TOP 10 PublicationID, PublicationTitle, Currency,
       SUM(NetOrderAmount_Clean) AS Total_Revenue
FROM dbo.vw_Publication_Clean
GROUP BY PublicationID, PublicationTitle, Currency
ORDER BY Total_Revenue DESC

-- Top 10 customers by revenue
SELECT TOP 10 CustomerID, CustomerName, Currency,
       SUM(NetOrderAmount_Clean) AS Total_Revenue
FROM dbo.vw_Publication_Clean
GROUP BY CustomerID, CustomerName, Currency
ORDER BY Total_Revenue DESC

-- Sales channel performance
SELECT SalesChannel, Currency,
       COUNT(*) AS Total_Orders,
       SUM(Quantity_Clean) AS Total_Quantity,
       SUM(NetOrderAmount_Clean) AS Revenue
FROM dbo.vw_Publication_Clean
GROUP BY SalesChannel, Currency

-- Average discount by publication category
SELECT PublicationCategory,
       AVG(DiscountPercent_Clean) AS Average_Discount_Percent
FROM dbo.vw_Publication_Clean
GROUP BY PublicationCategory

-- Return reason analysis
SELECT ReturnReason,
       COUNT(*) AS Total_Return_Records
FROM dbo.vw_Publication_Clean
WHERE NULLIF(LTRIM(RTRIM(ReturnReason)), '') IS NOT NULL
GROUP BY ReturnReason
ORDER BY Total_Return_Records DESC

-- Payment status by currencySELECT PaymentStatus, Currency,
SELECT PaymentStatus, Currency,
       COUNT(*) AS Total_Records,
       SUM(NetOrderAmount_Clean) AS Amount
FROM dbo.vw_Publication_Clean
GROUP BY PaymentStatus, Currency

-- Customer type revenue
SELECT CustomerType, Currency,
       COUNT(DISTINCT CustomerID) AS Customers,
       SUM(NetOrderAmount_Clean) AS Revenue
FROM dbo.vw_Publication_Clean
GROUP BY CustomerType, Currency

-- Average delivery days
SELECT AVG(CAST(DATEDIFF(DAY, OrderDate_Clean, DeliveryDate_Clean) AS DECIMAL(10,2)))
       AS Average_Delivery_Days
FROM dbo.vw_Publication_Clean
WHERE OrderDate_Clean IS NOT NULL
  AND DeliveryDate_Clean IS NOT NULL
  AND DeliveryDate_Clean >= OrderDate_Clean

-- Revenue by currency
SELECT Currency,
       SUM(NetOrderAmount_Clean) AS Revenue,
       COUNT(*) AS Order_Records
FROM dbo.vw_Publication_Clean
GROUP BY Currency
ORDER BY Revenue DESC;

--  High-value orders: top 20 in each currency
WITH OrderRank AS
(
    SELECT OrderID, CustomerName, Currency, NetOrderAmount_Clean,
           ROW_NUMBER() OVER
           (PARTITION BY Currency ORDER BY NetOrderAmount_Clean DESC) AS rn
    FROM dbo.vw_Publication_Clean
)
SELECT *
FROM OrderRank
WHERE rn <= 20
ORDER BY Currency, rn


-- Advanced SQL Queries

--  Rank publishers by revenue within each currency
WITH PublisherRevenue AS
(
    SELECT PublisherName, Currency,
           SUM(NetOrderAmount_Clean) AS Revenue
    FROM dbo.vw_Publication_Clean
    GROUP BY PublisherName, Currency
)
SELECT *,
       RANK() OVER
       (PARTITION BY Currency ORDER BY Revenue DESC) AS Revenue_Rank
FROM PublisherRevenue

-- Dense rank publications by revenue
WITH PublicationRevenue AS
(
    SELECT PublicationID, PublicationTitle, Currency,
           SUM(NetOrderAmount_Clean) AS Revenue
    FROM dbo.vw_Publication_Clean
    GROUP BY PublicationID, PublicationTitle, Currency
)
SELECT *,
       DENSE_RANK() OVER
       (PARTITION BY Currency ORDER BY Revenue DESC) AS Publication_Rank
FROM PublicationRevenue

-- CTE: Category-wise revenue
WITH CategoryRevenue AS
(
    SELECT PublicationCategory, Currency,
           SUM(NetOrderAmount_Clean) AS Revenue
    FROM dbo.vw_Publication_Clean
    GROUP BY PublicationCategory, Currency
)
SELECT *
FROM CategoryRevenue
ORDER BY Currency, Revenue DESC

-- Month-over-month revenue change
WITH MonthlyRevenue AS
(
    SELECT DATEFROMPARTS(YEAR(OrderDate_Clean), MONTH(OrderDate_Clean), 1) AS Sales_Month,
           Currency,
           SUM(NetOrderAmount_Clean) AS Revenue
    FROM dbo.vw_Publication_Clean
    WHERE OrderDate_Clean IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(OrderDate_Clean), MONTH(OrderDate_Clean), 1),
             Currency
),
PreviousMonth AS
(
    SELECT *,
           LAG(Revenue) OVER
           (PARTITION BY Currency ORDER BY Sales_Month) AS Previous_Revenue
    FROM MonthlyRevenue
)
SELECT *,
       Revenue - Previous_Revenue AS Revenue_Change,
       CAST((Revenue - Previous_Revenue) * 100.0 /
            NULLIF(Previous_Revenue, 0) AS DECIMAL(10,2)) AS Growth_Percent
FROM PreviousMonth

--  Running revenue total by currency
WITH DailyRevenue AS
(
    SELECT OrderDate_Clean, Currency,
           SUM(NetOrderAmount_Clean) AS Daily_Revenue
    FROM dbo.vw_Publication_Clean
    WHERE OrderDate_Clean IS NOT NULL
    GROUP BY OrderDate_Clean, Currency
)
SELECT *,
       SUM(Daily_Revenue) OVER
       (PARTITION BY Currency ORDER BY OrderDate_Clean
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Running_Revenue
FROM DailyRevenue;

-- Top 3 publications in each customer country and currency
WITH CountryPublication AS
(
    SELECT CustomerCountry, PublicationID, PublicationTitle, Currency,
           SUM(NetOrderAmount_Clean) AS Revenue
    FROM dbo.vw_Publication_Clean
    GROUP BY CustomerCountry, PublicationID, PublicationTitle, Currency
),
Ranked AS
(
    SELECT *,
           ROW_NUMBER() OVER
           (PARTITION BY CustomerCountry, Currency ORDER BY Revenue DESC) AS rn
    FROM CountryPublication
)
SELECT *
FROM Ranked
WHERE rn <= 3;

-- Customer revenue segmentation
WITH CustomerRevenue AS
(
    SELECT CustomerID, CustomerName, Currency,
           SUM(NetOrderAmount_Clean) AS Revenue
    FROM dbo.vw_Publication_Clean
    GROUP BY CustomerID, CustomerName, Currency
)
SELECT *,
       CASE
           WHEN Revenue >= 100000 THEN 'High Value'
           WHEN Revenue >= 50000 THEN 'Medium Value'
           ELSE 'Low Value'
       END AS Customer_Segment
FROM CustomerRevenue

-- Revenue contribution by publication category
WITH CategoryRevenue AS
(
    SELECT PublicationCategory, Currency,
           SUM(NetOrderAmount_Clean) AS Revenue
    FROM dbo.vw_Publication_Clean
    GROUP BY PublicationCategory, Currency
)
SELECT *,
       CAST(Revenue * 100.0 /
            NULLIF(SUM(Revenue) OVER (PARTITION BY Currency), 0)
            AS DECIMAL(10,2)) AS Revenue_Contribution_Percent
FROM CategoryRevenue;

-- Repeat customers
SELECT CustomerID, CustomerName,
       COUNT(DISTINCT OrderID) AS Total_Orders
FROM dbo.vw_Publication_Clean
GROUP BY CustomerID, CustomerName
HAVING COUNT(DISTINCT OrderID) > 1
ORDER BY Total_Orders DESC;

-- Publisher cumulative revenue contribution
WITH PublisherRevenue AS
(
    SELECT PublisherName, Currency,
           SUM(NetOrderAmount_Clean) AS Revenue
    FROM dbo.vw_Publication_Clean
    GROUP BY PublisherName, Currency
),
RunningPublisher AS
(
    SELECT *,
           SUM(Revenue) OVER
           (PARTITION BY Currency ORDER BY Revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Cumulative_Revenue,
           SUM(Revenue) OVER
           (PARTITION BY Currency) AS Total_Revenue
    FROM PublisherRevenue
)
SELECT *,
       CAST(Cumulative_Revenue * 100.0 /
            NULLIF(Total_Revenue, 0) AS DECIMAL(10,2)) AS Cumulative_Percent
FROM RunningPublisher;

-- Financial column conversion check
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(NetOrderAmount_Clean) AS Valid_Amounts,
    COUNT(*) - COUNT(NetOrderAmount_Clean) AS Invalid_Or_Blank_Amounts
FROM dbo.vw_Publication_Clean;

-- Date conversion check
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(OrderDate_Clean) AS Valid_Order_Dates,
    COUNT(*) - COUNT(OrderDate_Clean) AS Invalid_Or_Blank_Dates
FROM dbo.vw_Publication_Clean

-- Currency-wise revenue check
SELECT
    Currency,
    COUNT(*) AS Total_Records,
    SUM(NetOrderAmount_Clean) AS Total_Revenue,
    AVG(NetOrderAmount_Clean) AS Average_Order_Value
FROM dbo.vw_Publication_Clean
GROUP BY Currency
ORDER BY Currency