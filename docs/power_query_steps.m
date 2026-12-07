// ============================================================================
// Project: AdventureWorks Internet Sales & Customer Retention Analytics
// Layer: Power Query (M Language) — ETL, Parameterization & Column Pruning
// Source: SQL Server (AdventureWorksDW2025)
// ============================================================================


// ----------------------------------------------------------------------------
// 1. Environment Parameters (UAT -> Production ALM)
// ----------------------------------------------------------------------------

// Parameter: ServerName
"localhost" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true]

// Parameter: DatabaseName
"AdventureWorksDW2025" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true]


// ----------------------------------------------------------------------------
// 2. Fact Table: FactInternetSales
// Filters records >= 20110101 and retains only active keys & metric columns
// ----------------------------------------------------------------------------
let
    Source = Sql.Databases(ServerName, DatabaseName),
    AdventureWorksDW = Source{[Name=DatabaseName]}[Data],
    dbo_FactInternetSales = AdventureWorksDW{[Schema="dbo",Item="FactInternetSales"]}[Data],
    FilteredRows = Table.SelectRows(dbo_FactInternetSales, each [OrderDateKey] >= 20110101),
    SelectedColumns = Table.SelectColumns(
        FilteredRows,
        {
            "ProductKey",
            "CustomerKey",
            "OrderDateKey",
            "ShipDateKey",
            "SalesTerritoryKey",
            "SalesOrderNumber",
            "SalesAmount",
            "TotalProductCost",
            "TaxAmt",
            "Freight"
        }
    )
in
    SelectedColumns


// ----------------------------------------------------------------------------
// 3. Dimension: DimDate (Official Date Table)
// Filters CalendarYear >= 2011 to match FactInternetSales timeframe
// ----------------------------------------------------------------------------
let
    Source = Sql.Databases(ServerName, DatabaseName),
    AdventureWorksDW = Source{[Name=DatabaseName]}[Data],
    dbo_DimDate = AdventureWorksDW{[Schema="dbo",Item="DimDate"]}[Data],
    FilteredYears = Table.SelectRows(dbo_DimDate, each [CalendarYear] >= 2011),
    SelectedColumns = Table.SelectColumns(
        FilteredYears,
        {
            "DateKey",
            "FullDateAlternateKey",
            "CalendarYear",
            "EnglishMonthName"
        }
    )
in
    SelectedColumns


// ----------------------------------------------------------------------------
// 4. Dimension: DimProduct
// Prunes high-cardinality and binary image columns (e.g., LargePhoto)
// ----------------------------------------------------------------------------
let
    Source = Sql.Databases(ServerName, DatabaseName),
    AdventureWorksDW = Source{[Name=DatabaseName]}[Data],
    dbo_DimProduct = AdventureWorksDW{[Schema="dbo",Item="DimProduct"]}[Data],
    SelectedColumns = Table.SelectColumns(
        dbo_DimProduct,
        {
            "ProductKey",
            "EnglishProductName"
        }
    )
in
    SelectedColumns


// ----------------------------------------------------------------------------
// 5. Dimension: DimCustomer
// Prunes PII and high-cardinality attributes to optimize VertiPaq compression
// ----------------------------------------------------------------------------
let
    Source = Sql.Databases(ServerName, DatabaseName),
    AdventureWorksDW = Source{[Name=DatabaseName]}[Data],
    dbo_DimCustomer = AdventureWorksDW{[Schema="dbo",Item="DimCustomer"]}[Data],
    SelectedColumns = Table.SelectColumns(
        dbo_DimCustomer,
        {
            "CustomerKey"
        }
    )
in
    SelectedColumns


// ----------------------------------------------------------------------------
// 6. Dimension: DimSalesTerritory
// Retains country attribute for geographic analysis, RLS, and dynamic titles
// ----------------------------------------------------------------------------
let
    Source = Sql.Databases(ServerName, DatabaseName),
    AdventureWorksDW = Source{[Name=DatabaseName]}[Data],
    dbo_DimSalesTerritory = AdventureWorksDW{[Schema="dbo",Item="DimSalesTerritory"]}[Data],
    SelectedColumns = Table.SelectColumns(
        dbo_DimSalesTerritory,
        {
            "SalesTerritoryKey",
            "SalesTerritoryCountry"
        }
    )
in
    SelectedColumns


// ----------------------------------------------------------------------------
// 7. Dedicated Measures Container: _Measures
// Empty table created via Enter Data (Column1 hidden in Model View)
// ----------------------------------------------------------------------------
let
    Source = Table.FromRows(Json.Document(Binary.Decompress(Binary.FromText("i44FAA==", BinaryEncoding.Base64), Compression.Deflate)), let _t = ((type nullable text) meta [Serialized.Text = true]) in type table [Column1 = _t])
in
    Source
