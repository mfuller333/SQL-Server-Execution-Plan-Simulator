-- SQL Server Insider | SARGability | Run in order in one SSMS window.
-- Setup
SET NOCOUNT ON;

CREATE TABLE #SI_Customers
(
    CustomerID int        NOT NULL PRIMARY KEY,
    Region     varchar(5) NOT NULL
);

CREATE TABLE #SI_Orders
(
    OrderID    int          NOT NULL PRIMARY KEY,
    CustomerID int          NOT NULL,
    order_date datetime2(0) NOT NULL,
    Total      int          NOT NULL
);

-- Each day has 1,000 orders, one per minute from 00:00 through 16:39.
-- Generate every integer from 0 through 99,999.
WITH Digits (n) AS
(
    SELECT v.n
    FROM (VALUES (0), (1), (2), (3), (4),
                 (5), (6), (7), (8), (9)) AS v(n)
),
Numbers (i) AS
(
    SELECT a.n + 10 * b.n + 100 * c.n
         + 1000 * d.n + 10000 * e.n
    FROM Digits AS a
    CROSS JOIN Digits AS b
    CROSS JOIN Digits AS c
    CROSS JOIN Digits AS d
    CROSS JOIN Digits AS e
)
INSERT INTO #SI_Orders (OrderID, CustomerID, order_date, Total)
SELECT i + 1,
       i % 1000 + 1,
       DATEADD(MINUTE, i % 1000,
           DATEADD(DAY, i / 1000,
               CONVERT(datetime2(0), '20241001'))),
       10 + i % 91
FROM Numbers;

INSERT INTO #SI_Customers (CustomerID, Region)
SELECT DISTINCT
       CustomerID,
       CHOOSE((CustomerID - 1) % 4 + 1,
              'East', 'West', 'North', 'South')
FROM #SI_Orders;

CREATE INDEX IX_SI_Date
    ON #SI_Orders (order_date)
    INCLUDE (CustomerID);

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

GO

-- Exercise 1
-- A. Test the day
SELECT o.OrderID
FROM #SI_Orders AS o
WHERE DATEDIFF(DAY, '20250102', o.order_date) = 0;

-- B. Search the range
SELECT o.OrderID
FROM #SI_Orders AS o
WHERE o.order_date >= '20250102'
  AND o.order_date < '20250103';

GO

-- Exercise 2
-- A. Test the day
SELECT o.OrderID,
       c.Region
FROM #SI_Orders AS o
INNER JOIN #SI_Customers AS c
    ON c.CustomerID = o.CustomerID
WHERE DATEDIFF(DAY, '20250102', o.order_date) = 0;

-- B. Search the range
SELECT o.OrderID,
       c.Region
FROM #SI_Orders AS o
INNER JOIN #SI_Customers AS c
    ON c.CustomerID = o.CustomerID
WHERE o.order_date >= '20250102'
  AND o.order_date < '20250103';

GO

-- Exercise 3
-- A. Test the day
SELECT c.Region,
       COUNT_BIG(*) AS Orders
FROM #SI_Orders AS o
INNER JOIN #SI_Customers AS c
    ON c.CustomerID = o.CustomerID
WHERE DATEDIFF(DAY, '20250102', o.order_date) = 0
GROUP BY c.Region;

-- B. Search the range
SELECT c.Region,
       COUNT_BIG(*) AS Orders
FROM #SI_Orders AS o
INNER JOIN #SI_Customers AS c
    ON c.CustomerID = o.CustomerID
WHERE o.order_date >= '20250102'
  AND o.order_date < '20250103'
GROUP BY c.Region;

GO

-- Clean up
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

DROP TABLE #SI_Orders;
DROP TABLE #SI_Customers;
