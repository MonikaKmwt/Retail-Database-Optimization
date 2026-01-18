-- 1️ BASELINE PERFORMANCE TEST (BEFORE INDEXES)

-- Query 1: Total Revenue by Country
EXPLAIN ANALYZE
SELECT C.Country, SUM(Ii.Quantity * P.UnitPrice) AS Revenue
FROM Customers C
JOIN Invoices I ON C.CustomerID = I.CustomerID
JOIN InvoiceItems Ii ON I.InvoiceNo = Ii.InvoiceNo
JOIN Products P ON Ii.StockCode = P.StockCode
GROUP BY C.Country
ORDER BY Revenue DESC
LIMIT 10;

-- Query 2: Monthly Revenue Trends
EXPLAIN ANALYZE
SELECT DATE_TRUNC('month', I.InvoiceDate) AS Month,
       SUM(Ii.Quantity * P.UnitPrice) AS Revenue
FROM Invoices I
JOIN InvoiceItems Ii ON I.InvoiceNo = Ii.InvoiceNo
JOIN Products P ON Ii.StockCode = P.StockCode
GROUP BY Month
ORDER BY Month;

-- 2️ INDEX CREATION

DROP INDEX IF EXISTS idx_invoice_date;
DROP INDEX IF EXISTS idx_customer_country;
DROP INDEX IF EXISTS idx_invoiceitems_stockcode;
DROP INDEX IF EXISTS idx_products_description;
DROP INDEX IF EXISTS idx_invoice_customer;
DROP INDEX IF EXISTS idx_invoiceitems_invoice;

CREATE INDEX idx_customer_country ON Customers(Country);
CREATE INDEX idx_invoice_date ON Invoices(InvoiceDate);
CREATE INDEX idx_invoice_customer ON Invoices(CustomerID);
CREATE INDEX idx_invoiceitems_invoice ON InvoiceItems(InvoiceNo);
CREATE INDEX idx_invoiceitems_stockcode ON InvoiceItems(StockCode);
CREATE INDEX idx_products_description ON Products(Description);


-- 3 PERFORMANCE TEST (AFTER INDEXES)

EXPLAIN ANALYZE
SELECT C.Country, SUM(Ii.Quantity * P.UnitPrice) AS Revenue
FROM Customers C
JOIN Invoices I ON C.CustomerID = I.CustomerID
JOIN InvoiceItems Ii ON I.InvoiceNo = Ii.InvoiceNo
JOIN Products P ON Ii.StockCode = P.StockCode
GROUP BY C.Country
ORDER BY Revenue DESC
LIMIT 10;

EXPLAIN ANALYZE
SELECT DATE_TRUNC('month', I.InvoiceDate) AS Month,
       SUM(Ii.Quantity * P.UnitPrice) AS Revenue
FROM Invoices I
JOIN InvoiceItems Ii ON I.InvoiceNo = Ii.InvoiceNo
JOIN Products P ON Ii.StockCode = P.StockCode
GROUP BY Month
ORDER BY Month;
