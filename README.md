# Olist E-Commerce Sales Analytics Dashboard
### End-to-End SQL + MySQL + Power BI Analytics Pipeline

An end-to-end business analytics project built using the **Olist Brazilian E-Commerce Dataset**. The project includes a **MySQL** data preparation and analysis pipeline and an interactive **Power BI dashboard** with an embedded data model.

The objective of this project is to transform raw transactional data into actionable business insights covering sales performance, customer behavior, product performance, payment trends, and operational efficiency.

---

# Tech Stack

- **Database:** MySQL
- **Business Intelligence:** Power BI
- **Query Language:** SQL
- **Data Transformation:** Power Query
- **Analytics:** DAX
- **Connection:** ODBC
- **Dataset:** Olist Brazilian E-Commerce Dataset (Kaggle)

---

# Dataset

**Source:** Olist Brazilian E-Commerce Public Dataset (Kaggle)

The dataset contains information related to:

- Customers
- Orders
- Order Items
- Payments
- Products
- Product Category Translation

Dataset Size:

- **99K+ Orders**
- **96K+ Customers**
- **112K+ Order Items**
- **74 Product Categories**

---

# Project Architecture

```text
                Raw CSV Files
                      │
                      ▼
               MySQL Database
      (Data Cleaning & SQL Analysis)
                      │
                      ▼
              Clean Reporting Tables
      (clean_order_items, clean_products)
                      │
                      ▼
               ODBC Data Source
                      │
                      ▼
               Power Query (ETL)
                      │
                      ▼
               Power BI Data Model
                 (DAX Measures)
                      │
                      ▼
          Interactive Business Dashboard
```

The SQL pipeline prepares six reporting views for a MySQL connection through ODBC, preserving the Power BI model's existing table and column names. The read-only `Olist_MySQL` ODBC data source connects Power BI to those views.

---

# Business Objectives

- Monitor overall sales performance
- Analyze customer purchasing behavior
- Evaluate product category performance
- Understand customer geographic distribution
- Analyze payment preferences
- Monitor delivery performance
- Generate business recommendations through interactive dashboards

---

# Data Preparation & Cleaning

The data was cleaned and validated inside **MySQL** before visualization.

### Data Engineering Steps

- Imported six CSV datasets into MySQL using `LOAD DATA LOCAL INFILE`
- Created relational database schema
- Validated row counts and relationships
- Integrated Product Category Translation table
- Converted Portuguese category names into English
- Restricted reporting to January 2017 through August 2018, excluding the sparse 2016 launch period and the incomplete September and October 2018 records
- Built cleaned reporting tables:
  - `clean_order_items`
  - `clean_products`
- Validated KPIs using SQL before dashboard development
- Exposed six model-compatible reporting views to Power BI through ODBC
- Used a read-only reporting account for dashboard refresh

---

# SQL Analysis

The analytical workflow was performed in MySQL before visualization.

## SQL Operations

- Database creation
- CSV import
- Data validation
- Data cleaning
- Multi-table joins
- Aggregations
- Window functions
- KPI calculations
- Revenue analysis
- Customer analysis
- Product category analysis

## Key Metrics

- Total Revenue
- Total Orders
- Total Customers
- Average Order Value (AOV)
- Monthly Revenue Trend
- Delivery Success Rate
- Payment Method Distribution
- Order Status Distribution
- Top Product Categories
- Freight Cost Analysis

---

# Power BI Dashboard

Open the redesigned [Power BI report](Dashboard/Olist_dashboard.pbix) to explore three interactive pages. The report uses a consistent 1600 x 900 canvas, a shared navigation menu, metric-colored KPI cards, a navy and teal palette with chart-specific accents, and a dedicated filter row.

- **Overview:** Filter by state, payment method, order status, or product category.
- **Customer Analysis:** Filter by state, order status, or category and compare the top eight states and cities.
- **Product Analysis:** Filter by state, order status, or category and compare the top eight product categories across the relevant metrics.
- Select a chart category to explore related visuals on the same page.
- Use the filter's eraser or clear selection control to return to all values.

The reusable [Olist Power BI theme](Dashboard/Olist_Theme.json) supports consistent formatting.

---

## 1. Executive Overview

Provides a high-level summary of business performance.

### KPIs

- Revenue
- Orders
- Customers
- Average Order Value (AOV)
- Delivery Success Rate

### Visualizations

- Monthly Revenue Trend
- Top Product Categories
- Payment Method Distribution
- Order Fulfillment Status

---

## 2. Customer Analysis

Analyzes customer distribution and regional performance.

### KPIs

- Total Customers
- Total States
- Revenue per Customer
- Orders

### Visualizations

- Revenue by State
- Orders by State
- Customers by State
- Top Cities by Revenue

---

## 3. Product Analysis

Analyzes product category performance, order volume, and freight costs.

### KPIs

- Total Categories
- Top Category Revenue
- Order Items Count
- Top Category Orders

### Visualizations

- Revenue by Category
- Revenue vs Freight Cost
- Order Items by Category
- Category Average Order Value

---

# Executive Summary

| KPI | Value |
|------|-------:|
| Revenue | **R$13.45M** |
| Orders | **99.1K** |
| Customers | **95.8K** |
| Revenue-bearing orders | **97.9K** |
| Order Items | **111.8K** |
| Delivery Success Rate | **97.09%** |
| Average Order Value | **R$137.37** |

All reporting metrics use orders purchased from January 1, 2017 through August 31, 2018. Revenue, order items and average order value also exclude canceled and unavailable orders. Total orders and delivery success rate use all statuses within the reporting period. The payment chart measures payment value, which includes freight and reflects payment records.

---

# Key Business Insights

## Executive Overview

- Generated **R$13.45M** in product revenue across approximately **97.9K revenue-bearing orders**.
- Maintained a **97.09% delivery success rate**, indicating strong operational performance.
- Credit card payments accounted for the majority of transactions.
- Revenue demonstrated consistent growth throughout the reporting period.

---

## Customer Analysis

- São Paulo generated the highest revenue and order volume.
- Revenue is concentrated across a small number of states.
- Major metropolitan regions contribute the majority of business performance.
- Customer distribution closely aligns with revenue contribution.

---

## Product Analysis

- Health & Beauty generated the highest revenue.
- Revenue is concentrated among a limited number of product categories.
- High-revenue categories also incur relatively high freight costs.
- Product portfolio optimization should focus on top-performing categories.

---

# Dashboard Preview

Actual screenshots of the refreshed Power BI report for January 2017 through August 2018.

## Executive Overview

![Executive Overview](Dashboard/Overview.png)

---

## Customer Analysis

![Customer Analysis](Dashboard/Customer_Analysis.png)

---

## Product Analysis

![Product Analysis](Dashboard/Product_Analysis.png)

---

# Repository Structure

```text
E-Commerce-Sales-Analytics-Dashboard/
  README.md
  SQL/
    olist_analysis.sql
    setup_local_mysql.ps1
    verify_filter_cases.sql
  Dashboard/
    Overview.png
    Customer_Analysis.png
    Product_Analysis.png
    Olist_dashboard.pbix
    Olist_Theme.json
    PowerQuery/
    verify_filters.dax
  Insights/
    Business_Insights.md
  Dataset/
    Dataset_link.txt
```

---

# How to Run

## 1. SQL

Download the six source CSVs from the [Olist dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and place them in `Dataset/raw/`. This directory is excluded from version control.

Install MySQL Server 8.4 and the 64-bit MySQL Connector/ODBC. On Windows, run the project setup from the repository root:

```powershell
pwsh -File SQL/setup_local_mysql.ps1
```

The setup initializes a project-local MySQL instance on port 3307, loads the CSVs, builds the SQL reporting views, creates a read-only account, and registers the `Olist_MySQL` user DSN. Re-run it after updates to the CSV files. The generated database files and credentials reside in the ignored `.local/` directory.

If you already have MySQL running, enable local file imports for your project server and run `SQL/olist_analysis.sql` from the repository root using the MySQL client with `--local-infile=1`. Configure the 64-bit user DSN named `Olist_MySQL` for that database.

---

## 2. Power BI

1. Start the project-local MySQL database using the setup script.
2. Open `Dashboard/Olist_dashboard.pbix` in Power BI Desktop.
3. Select **Refresh** and authenticate to `dsn=Olist_MySQL` using the `olist_reader` database account. The setup stores its local password in `.local/mysql-reader.cnf`.
4. Explore the report using the filter controls and page navigation.

The M expressions in `Dashboard/PowerQuery/` reproduce the six Power BI table sources. They can also be used in Advanced Editor if you need to reconnect a copy of the report.

## Validation

`SQL/verify_filter_cases.sql` and `Dashboard/verify_filters.dax` compare seven measures for six selections: all data, state, payment type, order status, product category, and combined state/payment/status. The reporting period, revenue exclusions and average order value definitions are shared between the SQL pipeline and Power BI model.

---

# Future Improvements

- Create SQL reporting views (`vw_orders`, `vw_customers`, etc.)
- Add a dedicated Date table for DAX time intelligence.
- Organize DAX measures into a dedicated `_Measures` table.
- Extend the dashboard with profitability and customer lifetime value analysis.
- Publish the dashboard to Power BI Service.

---

# Repository

```
CSV Files
      ↓
MySQL Database
      ↓
SQL Cleaning & Analysis
      ↓
ODBC Connection
      ↓
Power Query
      ↓
Power BI Data Model
      ↓
Interactive Dashboard
```

---

# Author

## Ansh Agarwal

**Aspiring Data Analyst | Data Science Student**

**Skills**

- SQL
- MySQL
- Power BI
- Power Query
- DAX
- Python
- Data Visualization
- Data Cleaning
- Business Analytics
- Machine Learning

---

⭐ If you found this project useful, consider giving the repository a **Star**.
