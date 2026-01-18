# 🧾 Retail Database Optimization & Reporting System  

### 🚀 End-to-End Data Engineering | PostgreSQL Optimization | Streamlit Analytics  

A complete **Retail Data Engineering** project built with **SQL + PL/pgSQL + Streamlit**, designed to transform raw retail transactions into a high-performance analytical system.  
The project covers **ETL, schema design, query optimization, stored procedures, reporting functions, and interactive dashboards** — all running on **PostgreSQL**.
## 🧩 **Project Overview**

This project demonstrates how to:
- Design and normalize a **retail sales database**.  
- Load raw CSV data (`Online_Retail.csv`) into a PostgreSQL staging schema.  
- Create **optimized tables, indexes, and stored procedures**.  
- Automate daily summaries and return-rate calculations using **PL/pgSQL**.  
- Visualize results in an **interactive Streamlit dashboard**.

---

## 📊 **Dataset Info**
**Source:** `Online_Retail.csv`  
- Transactions between 2010–2011 from a UK-based online retailer.  
- ~541,909 records | 8 columns  
- Columns: `InvoiceNo`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `UnitPrice`, `CustomerID`, `Country`

---## ⚙️ **Tech Stack**

| Layer | Technology |
|--------|-------------|
| Database | **PostgreSQL 16**, **PL/pgSQL** |
| Backend | **Python 3.10**, **SQLAlchemy**, **Pandas** |
| Frontend | **Streamlit**, **Plotly** |
| Optimization | **CTEs**, **Indexes**, **Query Plans** |
| Version Control | **Git & GitHub** |

---

## 🧠 **Project Architecture**

```txt
Retail_DB_Optimization/
│
├── data/
│   └── Online_Retail.csv
│
├── sql/
│   ├── schema.sql            # Database DDL
│   ├── populate.sql          # Data population logic
│   ├── indexes.sql           # Performance optimization scripts
│   ├── procedures.sql        # Stored procedures and functions
│   ├── analytics_queries.sql # Reporting & analytics SQL
│
├── retail_dashboard/
│   └── app.py                # Streamlit dashboard app
│
├── venv/                     # Virtual environment (ignored)
└── README_SQL.md

🧩 Database Schema (ER Diagram)

Entities & Relationships:

Customers (CustomerID, Country)

Products (StockCode, Description, UnitPrice)

Invoices (InvoiceNo, InvoiceDate, CustomerID)

InvoiceItems (InvoiceNo, StockCode, Quantity, IsReturn)

Relationship Flow:

Customers ─< Invoices ─< InvoiceItems >─ Products

🧰 SQL Components
File	Purpose
schema.sql	Creates normalized schema + foreign keys
populate.sql	Loads clean data into final tables
indexes.sql	Adds performance indexes + EXPLAIN ANALYZE tests
procedures.sql	Defines stored procedures and PL/pgSQL functions
analytics_queries.sql	Business intelligence queries for reports
