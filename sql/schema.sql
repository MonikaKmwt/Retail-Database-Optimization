-- SCHEMA: Retail Database Optimization System

-- Drop existing tables if re-running
DROP TABLE IF EXISTS InvoiceItems, Invoices, Products, Customers CASCADE;


-- CUSTOMERS
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    Country VARCHAR(100)
);

-- PRODUCTS
CREATE TABLE Products (
    StockCode VARCHAR(20) PRIMARY KEY,
    Description TEXT,
    UnitPrice NUMERIC(10,2)
);


-- INVOICES
CREATE TABLE Invoices (
    InvoiceNo VARCHAR(20) PRIMARY KEY,
    InvoiceDate TIMESTAMP,
    CustomerID INT REFERENCES Customers(CustomerID)
);


-- INVOICE ITEMS
CREATE TABLE InvoiceItems (
    InvoiceNo VARCHAR(20) REFERENCES Invoices(InvoiceNo),
    StockCode VARCHAR(20) REFERENCES Products(StockCode),
    Quantity INT CHECK (Quantity >= 0),
    IsReturn BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (InvoiceNo, StockCode)
);


-- INDEXES (initial optimization)
CREATE INDEX idx_invoice_date ON Invoices(InvoiceDate);
CREATE INDEX idx_customer_country ON Customers(Country);
CREATE INDEX idx_invoiceitems_stockcode ON InvoiceItems(StockCode);
CREATE INDEX idx_products_description ON Products(Description);
