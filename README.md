# 📊 AdventureWorks Internet Sales & Customer Retention Analytics (Power BI)

[🇪🇸 Leer en Español](#-español) | [🇺🇸 Read in English](#-english)

---

## 🇪🇸 Español

### 📌 Descripción del Proyecto
Dashboard ejecutivo e interactivo desarrollado en **Power BI Desktop** conectado a **SQL Server (`AdventureWorksDW2025`)**. El reporte analiza el rendimiento comercial, tendencias interanuales, logística de envíos, distribución geográfica y retención de clientes de ventas por internet a partir del año **2011**.

Este proyecto implementa mejores prácticas de ingeniería de Business Intelligence: modelado en esquema estrella, optimización de memoria en Power Query (*Query Folding*), parametrización para migración entre ambientes (UAT/Producción), seguridad a nivel de fila (RLS) y cálculos avanzados en DAX.

### 🏗️ Arquitectura y Modelado de Datos
* **Modo de almacenamiento:** *Import* (motor columnar VertiPaq).
* **Esquema Estrella (*Star Schema*):**
  * **Tabla de Hechos:** `FactInternetSales` (filtrada desde origen a `OrderDateKey >= 20110101` y depurada de columnas innecesarias).
  * **Dimensiones:** `DimDate` (marcada como Tabla de Fechas oficial con `CalendarYear >= 2011`), `DimProduct`, `DimCustomer` y `DimSalesTerritory`.
* **Manejo de Fechas (*Role-Playing Dimension*):** Uso de una sola tabla `DimDate` conectada mediante relación activa a `OrderDateKey` (fecha de compra) y relación inactiva a `ShipDateKey` (fecha de envío), activada bajo demanda con `USERELATIONSHIP`.
* **Gobernanza y ALM:**
  * Parámetros en Power Query (`ServerName` y `DatabaseName`) para migración directa entre UAT y Producción en Power BI Service.
  * Seguridad a Nivel de Fila (**RLS**) configurada con roles territoriales (`Region_USA`, `Region_Australia`) y acceso ejecutivo global (`Global_Executive`).

### 📑 Estructura del Reporte (4 Páginas)
1. **01. Overview (Resumen Ejecutivo):** KPIs globales (Ventas, Impuestos, Flete, Ganancia Bruta, Margen %, Órdenes Únicas y Ticket Promedio), ventas por país con título dinámico (`SELECTEDVALUE`) y Top 3 productos más rentables.
2. **02. Time Trends (Tendencias Temporales):** Comparativa interanual (`Total Sales` vs. `Previous Year Sales`), crecimiento YoY con formato condicional por reglas y análisis de desfase entre órdenes realizadas vs. enviadas usando doble eje Y.
3. **03. Retention (Retención y Acumulados):** Matriz de ventas acumuladas anuales (`TOTALYTD`), participación de mercado por territorio (`REMOVEFILTERS`) y tasa de recompra de clientes por país con barras de datos.
4. **04. Geography (Distribución Geográfica):** Mapa interactivo con geocodificación por país y volumen de ventas escalado por tamaño de burbuja.

### 🖼️ Vistas Previas del Reporte
* **Resumen Ejecutivo:** `assets/01_overview.png`
* **Tendencias Temporales:** `assets/02_time_trends.png`
* **Retención y Acumulados:** `assets/03_retention.png`
* **Distribución Geográfica:** `assets/04_geography.png`
* **Modelo Estrella:** `assets/05_data_model.png`

### 🧮 Catálogo de Medidas DAX (`_Measures`)
El código completo de las fórmulas se encuentra respaldado en [`docs/dax_measures.dax`](docs/dax_measures.dax) y las transformaciones M en [`docs/power_query_steps.m`](docs/power_query_steps.m):

* **`01. Sales & Profit`:** `Total Sales`, `Total Cost`, `Gross Profit`, `Profit Margin` (`DIVIDE`), `Average Order Value`.
* **`02. Orders`:** `Total Unique Orders` (`DISTINCTCOUNT`), `Shipped Orders` (`USERELATIONSHIP`).
* **`03. Time Intelligence`:** `Previous Year Sales` (`SAMEPERIODLASTYEAR`), `YoY Sales Growth`, `YTD Sales` (`TOTALYTD`).
* **`04. Market Share & Customers`:** `All Territory Sales` (`REMOVEFILTERS`), `Territory Market Share %`, `Total Customers`, `Repeat Customers` (`FILTER` + `VALUES`), `Repeat Customer Rate %`.
* **`05. UX & Titles`:** `Dynamic Sales Title` (`SELECTEDVALUE`).

### 💡 Hallazgos Clave de Negocio
* **Crecimiento y Estacionalidad:** Tras una ligera contracción en 2012 (`-14.83%` YoY), las ventas en línea experimentaron un crecimiento acelerado en 2013 (`+179.87%` YoY) impulsado por la expansión del catálogo hacia accesorios y vestimenta, liderado en rentabilidad por la línea *Mountain-200*.
* **Brecha de Retención por Mercado:** Aunque **Estados Unidos** lidera en volumen total de clientes (`7,819`), presenta una tasa de recompra de **`22.23%`**, mientras que **Australia** alcanza una retención de **`71.87%`** (`2,581` de `3,591` clientes), evidenciando una oportunidad clave para replicar estrategias de fidelización en el mercado norteamericano.

---

## 🇺🇸 English

### 📌 Project Overview
Interactive executive dashboard built in **Power BI Desktop** connected to **SQL Server (`AdventureWorksDW2025`)**. The report analyzes commercial performance, year-over-year trends, shipping logistics, geographic distribution, and customer retention for internet sales starting from **2011**.

This project implements Business Intelligence engineering best practices: star-schema data modeling, memory optimization in Power Query (*Query Folding*), environment parameterization (UAT/Production), Row-Level Security (RLS), and advanced DAX calculations.

### 🏗️ Architecture & Data Modeling
* **Storage Mode:** *Import* (VertiPaq columnar engine).
* **Star Schema:**
  * **Fact Table:** `FactInternetSales` (filtered at source to `OrderDateKey >= 20110101` and stripped of unused columns).
  * **Dimensions:** `DimDate` (marked as official Date Table with `CalendarYear >= 2011`), `DimProduct`, `DimCustomer`, and `DimSalesTerritory`.
* **Role-Playing Date Dimension:** Single `DimDate` table connected via an active relationship to `OrderDateKey` (order date) and an inactive relationship to `ShipDateKey` (ship date), activated on demand using `USERELATIONSHIP`.
* **Governance & ALM:**
  * Power Query parameters (`ServerName` and `DatabaseName`) for seamless UAT-to-Production deployment in Power BI Service.
  * Row-Level Security (**RLS**) configured with territorial roles (`Region_USA`, `Region_Australia`) and unrestricted executive access (`Global_Executive`).

### 📑 Report Structure (4 Pages)
1. **01. Overview:** Global KPIs (Sales, Tax, Freight, Gross Profit, Profit Margin %, Unique Orders, and Average Order Value), sales by country with a dynamic `SELECTEDVALUE` title, and Top 3 most profitable products.
2. **02. Time Trends:** Year-over-year comparison (`Total Sales` vs. `Previous Year Sales`), rule-based conditional formatting for YoY growth, and order-to-ship lag analysis using dual Y-axes.
3. **03. Retention:** Cumulative annual sales matrix (`TOTALYTD`), territory market share (`REMOVEFILTERS`), and repeat customer rate by country with data bars.
4. **04. Geography:** Interactive map with country-level geocoding and bubble sizes scaled by total sales volume.

### 🖼️ Report Previews
* **Executive Overview:** `assets/01_overview.png`
* **Time Trends:** `assets/02_time_trends.png`
* **Retention & YTD:** `assets/03_retention.png`
* **Geographic Distribution:** `assets/04_geography.png`
* **Star Schema Data Model:** `assets/05_data_model.png`

### 🧮 DAX Measures Catalog (`_Measures`)
Full DAX formulas are backed up in [`docs/dax_measures.dax`](docs/dax_measures.dax) and M transformations in [`docs/power_query_steps.m`](docs/power_query_steps.m):

* **`01. Sales & Profit`:** `Total Sales`, `Total Cost`, `Gross Profit`, `Profit Margin` (`DIVIDE`), `Average Order Value`.
* **`02. Orders`:** `Total Unique Orders` (`DISTINCTCOUNT`), `Shipped Orders` (`USERELATIONSHIP`).
* **`03. Time Intelligence`:** `Previous Year Sales` (`SAMEPERIODLASTYEAR`), `YoY Sales Growth`, `YTD Sales` (`TOTALYTD`).
* **`04. Market Share & Customers`:** `All Territory Sales` (`REMOVEFILTERS`), `Territory Market Share %`, `Total Customers`, `Repeat Customers` (`FILTER` + `VALUES`), `Repeat Customer Rate %`.
* **`05. UX & Titles`:** `Dynamic Sales Title` (`SELECTEDVALUE`).

### 💡 Key Business Insights
* **Growth & Seasonality:** Following a slight contraction in 2012 (`-14.83%` YoY), online sales surged in 2013 (`+179.87%` YoY) driven by catalog expansion into accessories and apparel, with the *Mountain-200* bike line leading overall profitability.
* **Market Retention Gap:** While the **United States** leads in total customer volume (`7,819`), its repeat purchase rate sits at **`22.23%`**, whereas **Australia** achieves a **`71.87%`** retention rate (`2,581` out of `3,591` customers)—highlighting a major opportunity to replicate Australian loyalty strategies in the US market.

---

## 🛠️ Tech Stack / Tecnologías
* **Power BI Desktop** (Star Schema Modeling, DAX, Power Query / M Language, RLS)
* **Microsoft SQL Server** (`AdventureWorksDW2025`)
