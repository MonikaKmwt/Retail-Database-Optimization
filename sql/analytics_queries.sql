
-- Retail Database Optimization & Reporting System

-- 1️ Top 10 Products by Total Revenue

SELECT 
    P.Description AS product_name,
    ROUND(SUM(Ii.Quantity * P.UnitPrice), 2) AS total_revenue,
    SUM(Ii.Quantity) AS total_units_sold
FROM InvoiceItems Ii
JOIN Products P ON Ii.StockCode = P.StockCode
JOIN Invoices I ON Ii.InvoiceNo = I.InvoiceNo
WHERE Ii.IsReturn = FALSE
GROUP BY P.Description
ORDER BY total_revenue DESC
LIMIT 10;


-- 2️ Top 10 Countries by Revenue
\
SELECT 
    C.Country,
    ROUND(SUM(Ii.Quantity * P.UnitPrice), 2) AS total_revenue,
    COUNT(DISTINCT I.InvoiceNo) AS total_invoices,
    COUNT(DISTINCT C.CustomerID) AS unique_customers
FROM InvoiceItems Ii
JOIN Invoices I ON Ii.InvoiceNo = I.InvoiceNo
JOIN Customers C ON I.CustomerID = C.CustomerID
JOIN Products P ON Ii.StockCode = P.StockCode
WHERE Ii.IsReturn = FALSE
GROUP BY C.Country
ORDER BY total_revenue DESC
LIMIT 10;


-- 3️ Monthly Revenue & Returns Trend

SELECT 
    DATE_TRUNC('month', I.InvoiceDate)::DATE AS month,
    ROUND(SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity * P.UnitPrice ELSE 0 END), 2) AS total_sales,
    ROUND(SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity * P.UnitPrice ELSE 0 END), 2) AS total_returns,
    ROUND(SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity * P.UnitPrice ELSE 0 END)
        - SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity * P.UnitPrice ELSE 0 END), 2) AS net_revenue
FROM InvoiceItems Ii
JOIN Invoices I ON Ii.InvoiceNo = I.InvoiceNo
JOIN Products P ON Ii.StockCode = P.StockCode
GROUP BY 1
ORDER BY 1;


-- 4️ Daily Return Rate (using your function)

SELECT * FROM fn_return_rate_by_date();


-- 5️ Customer Lifetime Value (CLV)

SELECT 
    C.CustomerID,
    C.Country,
    ROUND(SUM(
        CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity * P.UnitPrice ELSE -Ii.Quantity * P.UnitPrice END
    ), 2) AS lifetime_value,
    COUNT(DISTINCT I.InvoiceNo) AS total_invoices
FROM Customers C
JOIN Invoices I ON C.CustomerID = I.CustomerID
JOIN InvoiceItems Ii ON I.InvoiceNo = Ii.InvoiceNo
JOIN Products P ON Ii.StockCode = P.StockCode
GROUP BY C.CustomerID, C.Country
HAVING SUM(Ii.Quantity * P.UnitPrice) > 0
ORDER BY lifetime_value DESC
LIMIT 10;


-- 6️ Return Rate by Product Category

SELECT 
    P.Description AS product_name,
    SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity ELSE 0 END) AS total_returns,
    SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity ELSE 0 END) AS total_sold,
    ROUND(
        (SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity ELSE 0 END)::NUMERIC /
         NULLIF(SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity ELSE 0 END), 0)) * 100, 2
    ) AS return_rate
FROM InvoiceItems Ii
JOIN Products P ON Ii.StockCode = P.StockCode
GROUP BY P.Description
HAVING SUM(Ii.Quantity) > 20
ORDER BY return_rate DESC
LIMIT 10;


-- 7️ Revenue Contribution by Country (% of Total)

WITH CountryRevenue AS (
    SELECT 
        C.Country,
        SUM(Ii.Quantity * P.UnitPrice) AS revenue
    FROM InvoiceItems Ii
    JOIN Invoices I ON Ii.InvoiceNo = I.InvoiceNo
    JOIN Customers C ON I.CustomerID = C.CustomerID
    JOIN Products P ON Ii.StockCode = P.StockCode
    WHERE Ii.IsReturn = FALSE
    GROUP BY C.Country
)
SELECT 
    Country,
    ROUND(revenue, 2) AS revenue,
    ROUND((revenue / SUM(revenue) OVER()) * 100, 2) AS percent_of_total
FROM CountryRevenue
ORDER BY revenue DESC;
