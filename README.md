# 📊 AdventureWorks Internet Sales & Customer Retention Analytics (Power BI)

## 📌 Project Overview
Interactive executive dashboard built in **Power BI Desktop** connected to **SQL Server (`AdventureWorksDW2025`)**. The report analyzes commercial performance, year-over-year trends, shipping logistics, geographic distribution, and customer retention for internet sales starting from **2011**.

This project implements Business Intelligence engineering best practices: star-schema data modeling, memory optimization in Power Query (*Query Folding*), environment parameterization (UAT/Production), Row-Level Security (RLS), and advanced DAX calculations.

---

## 🏗️ Architecture & Data Modeling
* **Storage Mode:** *Import* (VertiPaq columnar engine).
* **Star Schema:**
  * **Fact Table:** `FactInternetSales` (filtered at source to `OrderDateKey >= 20110101` and stripped of unused columns).
  * **Dimensions:** `DimDate` (marked as official Date Table with `CalendarYear >= 2011`), `DimProduct`, `DimCustomer`, and `DimSalesTerritory`.
* **Role-Playing Date Dimension:** Single `DimDate` table connected via an active relationship to `OrderDateKey` (order date) and an inactive relationship to `ShipDateKey` (ship date), activated on demand using `USERELATIONSHIP`.
* **Governance & ALM:**
  * Power Query parameters (`ServerName` and `DatabaseName`) for seamless UAT-to-Production deployment in Power BI Service.
  * Row-Level Security (**RLS**) configured with territorial roles (`Region_USA`, `Region_Australia`) and unrestricted executive access (`Global_Executive`).

---

## 📑 Report Structure (4 Pages)
1. **01. Overview:** Global KPIs (Sales, Tax, Freight, Gross Profit, Profit Margin %, Unique Orders, and Average Order Value), sales by country with a dynamic `SELECTEDVALUE` title, and Top 3 most profitable products.
2. **02. Time Trends:** Year-over-year comparison (`Total Sales` vs. `Previous Year Sales`), rule-based conditional formatting for YoY growth, and order-to-ship lag analysis using dual Y-axes.
3. **03. Retention:** Cumulative annual sales matrix (`TOTALYTD`), territory market share (`REMOVEFILTERS`), and repeat customer rate by country with data bars.
4. **04. Geography:** Interactive map with country-level geocoding and bubble sizes scaled by total sales volume.

---

## 🧮 DAX Measures Catalog (`_Measures`)

### `01. Sales & Profit`
* **`Total Sales`**: `SUM(FactInternetSales[SalesAmount])` — Total gross revenue.
* **`Total Cost`**: `SUM(FactInternetSales[TotalProductCost])` — Total product cost of goods sold.
* **`Gross Profit`**: `[Total Sales] - [Total Cost]` — Net gross profit.
* **`Profit Margin`**: `DIVIDE([Gross Profit], [Total Sales])` — Percentage profit margin.
* **`Average Order Value`**: `DIVIDE([Total Sales], [Total Unique Orders])` — Average revenue per unique order.

### `02. Orders`
* **`Total Unique Orders`**: `DISTINCTCOUNT(FactInternetSales[SalesOrderNumber])` — Total unique orders by order date.
* **`Shipped Orders`**: `CALCULATE([Total Unique Orders], USERELATIONSHIP(DimDate[DateKey], FactInternetSales[ShipDateKey]))` — Total unique orders evaluated by ship date.

### `03. Time Intelligence`
* **`Previous Year Sales`**: `CALCULATE([Total Sales], SAMEPERIODLASTYEAR(DimDate[FullDateAlternateKey]))` — Revenue for the same period in the prior year.
* **`YoY Sales Growth`**: `DIVIDE([Total Sales] - [Previous Year Sales], [Previous Year Sales])` — Year-over-year percentage growth or decline.
* **`YTD Sales`**: `TOTALYTD([Total Sales], DimDate[FullDateAlternateKey])` — Cumulative year-to-date running total.

### `04. Market Share & Customers`
* **`All Territory Sales`**: `CALCULATE([Total Sales], REMOVEFILTERS(DimSalesTerritory))` — Constant global sales ignoring territory filters.
* **`Territory Market Share %`**: `DIVIDE([Total Sales], [All Territory Sales])` — Each country's percentage share of global revenue.
* **`Total Customers`**: `DISTINCTCOUNT(FactInternetSales[CustomerKey])` — Total unique customers.
* **`Repeat Customers`**: `CALCULATE([Total Customers], FILTER(VALUES(FactInternetSales[CustomerKey]), [Total Unique Orders] > 1))` — Customers with more than one historical order.
* **`Repeat Customer Rate %`**: `DIVIDE([Repeat Customers], [Total Customers])` — Customer retention/repeat purchase rate.

### `05. UX & Titles`
* **`Dynamic Sales Title`**: `"Sales Performance — " & SELECTEDVALUE(DimSalesTerritory[SalesTerritoryCountry], "All Territories")` — Dynamic header reacting to territory selections.

---

## 💡 Key Business Insights
* **Growth & Seasonality:** Following a slight contraction in 2012 (`-14.83%` YoY), online sales surged in 2013 (`+179.87%` YoY) driven by catalog expansion into accessories and apparel, with the *Mountain-200* bike line leading overall profitability.
* **Market Retention Gap:** While the **United States** leads in total customer volume (`7,819`), its repeat purchase rate sits at **`22.23%`**, whereas **Australia** achieves a **`71.87%`** retention rate (`2,581` out of `3,591` customers)—highlighting a major opportunity to replicate Australian loyalty strategies in the US market.

---

## 🛠️ Tech Stack
* **Power BI Desktop** (Star Schema Modeling, DAX, Power Query / M Language, RLS)
* **Microsoft SQL Server** (`AdventureWorksDW2025`)
