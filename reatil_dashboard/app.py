import streamlit as st
import pandas as pd
import plotly.express as px
import psycopg2
from sqlalchemy import create_engine

# STREAMLIT RETAIL DASHBOARD
st.set_page_config(page_title="Retail Analytics Dashboard", layout="wide")


# DATABASE CONNECTION

def get_connection():
    return psycopg2.connect(
        host="localhost",
        database="retail_db",
        user="postgres",
        password="Your_Password"   # Update with your actual password
    )

@st.cache_data
def run_query(query):
    conn = get_connection()
    df = pd.read_sql(query, conn)
    conn.close()
    return df


# DASHBOARD TITLE & INTRO

st.title("Retail Database Optimization & Reporting System")
st.markdown("A live analytics dashboard powered by PostgreSQL + PL/pgSQL + Streamlit.")


# KPI METRICS SECTION

st.header("Key Performance Indicators")

kpi_query = """
SELECT
    COUNT(DISTINCT C.CustomerID) AS total_customers,
    COUNT(DISTINCT I.InvoiceNo) AS total_invoices,
    ROUND(SUM(Ii.Quantity * P.UnitPrice), 2) AS total_revenue,
    ROUND(SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity * P.UnitPrice ELSE 0 END), 2) AS total_returns
FROM InvoiceItems Ii
JOIN Invoices I ON Ii.InvoiceNo = I.InvoiceNo
JOIN Customers C ON I.CustomerID = C.CustomerID
JOIN Products P ON Ii.StockCode = P.StockCode;
"""
kpi = run_query(kpi_query).iloc[0]

col1, col2, col3, col4 = st.columns(4)
col1.metric("Customers", int(kpi['total_customers']))
col2.metric("Invoices", int(kpi['total_invoices']))
col3.metric("Total Revenue ($)", round(kpi['total_revenue'], 2))
col4.metric("Returns ($)", round(kpi['total_returns'], 2))


# MONTHLY REVENUE TREND

st.header("Monthly Revenue & Returns Trend")

monthly_query = """
SELECT DATE_TRUNC('month', I.InvoiceDate)::DATE AS month,
       SUM(CASE WHEN Ii.IsReturn = FALSE THEN Ii.Quantity * P.UnitPrice ELSE 0 END) AS total_sales,
       SUM(CASE WHEN Ii.IsReturn = TRUE THEN Ii.Quantity * P.UnitPrice ELSE 0 END) AS total_returns
FROM InvoiceItems Ii
JOIN Invoices I ON Ii.InvoiceNo = I.InvoiceNo
JOIN Products P ON Ii.StockCode = P.StockCode
GROUP BY 1
ORDER BY 1;
"""
monthly = run_query(monthly_query)
monthly["net_revenue"] = monthly["total_sales"] - monthly["total_returns"]

fig1 = px.line(monthly, x="month", y=["total_sales", "total_returns", "net_revenue"],
               title="Monthly Revenue and Returns Trend",
               labels={"value": "Amount ($)", "month": "Month"})
st.plotly_chart(fig1, use_container_width=True)


# TOP PRODUCTS

st.header("Top 10 Products by Revenue")

product_query = """
SELECT P.Description AS product_name,
       ROUND(SUM(Ii.Quantity * P.UnitPrice), 2) AS total_revenue
FROM InvoiceItems Ii
JOIN Products P ON Ii.StockCode = P.StockCode
WHERE Ii.IsReturn = FALSE
GROUP BY P.Description
ORDER BY total_revenue DESC
LIMIT 10;
"""
products = run_query(product_query)

fig2 = px.bar(products, x="product_name", y="total_revenue", text="total_revenue",
              title="Top 10 Best-Selling Products")
fig2.update_layout(xaxis_tickangle=-45)
st.plotly_chart(fig2, use_container_width=True)

# COUNTRY REVENUE DISTRIBUTION

st.header("Revenue by Country")

country_query = """
SELECT C.Country,
       ROUND(SUM(Ii.Quantity * P.UnitPrice), 2) AS total_revenue
FROM InvoiceItems Ii
JOIN Invoices I ON Ii.InvoiceNo = I.InvoiceNo
JOIN Customers C ON I.CustomerID = C.CustomerID
JOIN Products P ON Ii.StockCode = P.StockCode
WHERE Ii.IsReturn = FALSE
GROUP BY C.Country
ORDER BY total_revenue DESC
LIMIT 10;
"""
country = run_query(country_query)

fig3 = px.pie(country, names="country", values="total_revenue", title="Top 10 Countries by Revenue")
st.plotly_chart(fig3, use_container_width=True)


# DAILY RETURN RATE (FROM FUNCTION)

st.header("Daily Return Rate (%)")

returns_query = "SELECT * FROM fn_return_rate_by_date();"
returns = run_query(returns_query)

fig4 = px.line(returns, x="sale_date", y="return_rate",
               title="Daily Return Rate (%) Over Time")
st.plotly_chart(fig4, use_container_width=True)

st.dataframe(returns.tail(10), use_container_width=True)
