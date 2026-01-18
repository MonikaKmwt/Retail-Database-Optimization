-- 1️ STORED PROCEDURE: Daily Sales Summary

-- Purpose: Aggregate total revenue, total returns, and net revenue per date.

CREATE OR REPLACE FUNCTION sp_daily_sales_summary(target_date DATE)
RETURNS TABLE(
    sale_date DATE,
    total_sales NUMERIC,
    total_returns NUMERIC,
    net_revenue NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        DATE(I.InvoiceDate) AS sale_date,
        SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity * P.UnitPrice ELSE 0 END) AS total_sales,
        SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity * P.UnitPrice ELSE 0 END) AS total_returns,
        SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity * P.UnitPrice ELSE 0 END) -
        SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity * P.UnitPrice ELSE 0 END) AS net_revenue
    FROM InvoiceItems Ii
    JOIN Invoices I ON Ii.InvoiceNo = I.InvoiceNo
    JOIN Products P ON Ii.StockCode = P.StockCode
    WHERE DATE(I.InvoiceDate) = target_date
    GROUP BY sale_date;
END;
$$ LANGUAGE plpgsql;

-- Example Usage:
-- SELECT * FROM sp_daily_sales_summary('2011-12-01');


-- 2️ FUNCTION: Invoice Total Calculator
-- Purpose: Return the total value (sales - returns) for a given invoice.

CREATE OR REPLACE FUNCTION fn_invoice_total(inv_no VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    total NUMERIC;
BEGIN
    SELECT 
        COALESCE(
            SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity * P.UnitPrice ELSE -1 * Ii.Quantity * P.UnitPrice END), 
            0
        )
    INTO total
    FROM InvoiceItems Ii
    JOIN Products P ON Ii.StockCode = P.StockCode
    WHERE Ii.InvoiceNo = inv_no;

    RETURN total;
END;
$$ LANGUAGE plpgsql;

-- Example Usage:
-- SELECT fn_invoice_total('536365');


-- 3️ FUNCTION: Daily Return Rate Report
-- Purpose: Calculates the percentage of items returned per day.

CREATE OR REPLACE FUNCTION fn_return_rate_by_date()
RETURNS TABLE(
    sale_date DATE,
    total_items_sold BIGINT,
    total_items_returned BIGINT,
    return_rate NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        DATE(I.InvoiceDate) AS sale_date,
        SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity ELSE 0 END) AS total_items_sold,
        SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity ELSE 0 END) AS total_items_returned,
        ROUND(
            (SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity ELSE 0 END)::NUMERIC /
             NULLIF(SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity ELSE 0 END), 0)) * 100, 2
        ) AS return_rate
    FROM InvoiceItems Ii
    JOIN Invoices I ON Ii.InvoiceNo = I.InvoiceNo
    GROUP BY sale_date
    ORDER BY sale_date;
END;
$$ LANGUAGE plpgsql;

-- Example Usage:
-- SELECT * FROM fn_return_rate_by_date();
