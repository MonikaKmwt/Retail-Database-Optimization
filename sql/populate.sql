-- 1 Insert unique customers

INSERT INTO Customers (CustomerID, Country)
SELECT DISTINCT customerid::INT, country
FROM staging_retail
WHERE customerid IS NOT NULL
ON CONFLICT (CustomerID) DO NOTHING;

-- 2 Insert unique products
INSERT INTO Products (StockCode, Description, UnitPrice)
SELECT DISTINCT stockcode, description, unitprice
FROM staging_retail
WHERE stockcode IS NOT NULL
ON CONFLICT (StockCode) DO NOTHING;

-- 3️ Insert invoices (only valid customers)

INSERT INTO Invoices (InvoiceNo, InvoiceDate, CustomerID)
SELECT DISTINCT invoiceno, invoicedate, customerid::INT
FROM staging_retail
WHERE invoiceno IS NOT NULL
  AND customerid IS NOT NULL
  AND customerid::INT IN (SELECT customerid FROM customers)
ON CONFLICT (InvoiceNo) DO NOTHING;

-- 4️ Insert invoice items with return handling

INSERT INTO InvoiceItems (InvoiceNo, StockCode, Quantity, IsReturn)
SELECT invoiceno,
       stockcode,
       ABS(quantity) AS quantity,
       (quantity < 0) AS isreturn
FROM staging_retail
WHERE invoiceno IS NOT NULL
  AND stockcode IS NOT NULL
  AND quantity <> 0
  AND invoiceno IN (SELECT invoiceno FROM invoices)
  AND stockcode IN (SELECT stockcode FROM products)
ON CONFLICT (InvoiceNo, StockCode) DO NOTHING;

-- Verification summary
SELECT 
    (SELECT COUNT(*) FROM Customers) AS total_customers,
    (SELECT COUNT(*) FROM Products) AS total_products,
    (SELECT COUNT(*) FROM Invoices) AS total_invoices,
    (SELECT COUNT(*) FROM InvoiceItems) AS total_invoice_items,
    (SELECT COUNT(*) FROM InvoiceItems WHERE IsReturn = TRUE) AS total_returns;
