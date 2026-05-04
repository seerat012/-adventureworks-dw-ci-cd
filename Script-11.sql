INSERT INTO AdventureWorksDW_seerat.dbo.FactAdditionalInternationalProductDescription
(
    ProductKey,
    CultureName,
    ProductDescription,
    LoadDate
)
SELECT 
    vpd.ProductID,       
    c.Name,              
    vpd.Description,
    GETDATE() 
FROM AdventureWorks.Production.vProductAndDescription vpd
JOIN AdventureWorks.Production.Culture c
    ON vpd.CultureID = c.CultureID
WHERE c.ModifiedDate > ISNULL(@LastLoadDate,'1900-01-01');





INSERT INTO AdventureWorksDW_seerat.dbo.FactCallCenter (
    DateKey, [Date], WageType, Shift, LevelOneOperators, LevelTwoOperators,
    TotalOperators, Calls, AutomaticResponses, Orders, IssuesRaised,
    AverageTimePerIssue, ServiceGrade
)
SELECT
    d.DateKey,
    d.FullDateAlternateKey AS [Date],
    CASE                                    -- WageType pehle
        WHEN d.DayNumberOfWeek IN (1, 7) THEN 'holiday'
        ELSE 'weekday'
    END AS WageType,
    s.Shift,                                -- Shift baad mein
    5 AS LevelOneOperators,
    2 AS LevelTwoOperators,
    7 AS TotalOperators,
    CAST(RAND(CHECKSUM(NEWID())) * 100 + 50 AS INT) AS Calls,
    CAST(RAND(CHECKSUM(NEWID())) * 20 AS INT) AS AutomaticResponses,
    CAST(RAND(CHECKSUM(NEWID())) * 15 AS INT) AS Orders,
    CAST(RAND(CHECKSUM(NEWID())) * 5 AS INT) AS IssuesRaised,
    CAST(RAND(CHECKSUM(NEWID())) * 60 + 120 AS SMALLINT) AS AverageTimePerIssue,
    0.85 + (RAND(CHECKSUM(NEWID())) * 0.1) AS ServiceGrade
FROM AdventureWorksDW_seerat.dbo.DimDate d
CROSS JOIN (
    SELECT 'AM' AS Shift UNION ALL
    SELECT 'PM' AS Shift UNION ALL
    SELECT 'Midnight' AS Shift
) s
WHERE d.FullDateAlternateKey > ISNULL(@Date, '1900-01-01');





INSERT INTO AdventureWorksDW_seerat.dbo.FactCurrencyRate (
    CurrencyKey,
    DateKey,
    AverageRate,
    EndOfDayRate,
    Date
)
SELECT
    c.CurrencyKey,
    d.DateKey,
    ROUND(RAND(CHECKSUM(NEWID())) * 5 + 0.5, 4) AS AverageRate,
    ROUND(RAND(CHECKSUM(NEWID())) * 5 + 0.5, 4) AS EndOfDayRate,
    d.FullDateAlternateKey AS [Date]
FROM AdventureWorksDW_seerat.dbo.DimDate d
CROSS JOIN AdventureWorksDW_seerat.dbo.DimCurrency c
WHERE d.FullDateAlternateKey > ISNULL(@Date, '1900-01-01');





INSERT INTO AdventureWorksDW_seerat.dbo.FactFinance (
    DateKey,
    OrganizationKey,
    DepartmentGroupKey,
    ScenarioKey,
    AccountKey,
    Amount,
    Date
)
SELECT
    d.DateKey,
    o.OrganizationKey,
    dg.DepartmentGroupKey,
    s.ScenarioKey,
    a.AccountKey,
    ROUND(RAND(CHECKSUM(NEWID())) * 100000 + 1000, 2) AS Amount,
    d.FullDateAlternateKey AS [Date]
FROM AdventureWorksDW_seerat.dbo.DimDate d
CROSS JOIN AdventureWorksDW_seerat.dbo.DimOrganization o
CROSS JOIN AdventureWorksDW_seerat.dbo.DimDepartmentGroup dg
CROSS JOIN AdventureWorksDW_seerat.dbo.DimScenario s
CROSS JOIN AdventureWorksDW_seerat.dbo.DimAccount a
WHERE d.DayNumberOfMonth = 1
AND d.FullDateAlternateKey BETWEEN '2016-01-01' AND '2016-12-31'
AND d.FullDateAlternateKey > ISNULL(@Date, '1900-01-01');





INSERT INTO AdventureWorksDW_seerat.dbo.FactInternetSales (
    ProductKey, OrderDateKey, DueDateKey, ShipDateKey, CustomerKey, PromotionKey, CurrencyKey,
    SalesTerritoryKey, SalesOrderNumber, SalesOrderLineNumber, RevisionNumber, OrderQuantity,
    UnitPrice, ExtendedAmount, UnitPriceDiscountPct, DiscountAmount, ProductStandardCost,
    TotalProductCost, SalesAmount, TaxAmt, Freight, CarrierTrackingNumber, CustomerPONumber,
    OrderDate, DueDate, ShipDate
)
SELECT
    p.ProductKey,
    d1.DateKey AS OrderDateKey,
    d2.DateKey AS DueDateKey,
    d3.DateKey AS ShipDateKey,
    c.CustomerKey,
    pr.PromotionKey,
    ISNULL(curr.CurrencyKey, 1) AS CurrencyKey,
    st.SalesTerritoryKey,
    soh.SalesOrderNumber,
    CAST(sod.SalesOrderDetailID AS INT) AS SalesOrderLineNumber,
    CAST(soh.RevisionNumber AS INT) AS RevisionNumber,
    sod.OrderQty AS OrderQuantity,
    sod.UnitPrice,
    (sod.OrderQty * sod.UnitPrice) AS ExtendedAmount,
    sod.UnitPriceDiscount AS UnitPriceDiscountPct,
    (sod.OrderQty * sod.UnitPrice * sod.UnitPriceDiscount) AS DiscountAmount,
    p.StandardCost AS ProductStandardCost,
    (sod.OrderQty * p.StandardCost) AS TotalProductCost,
    sod.LineTotal AS SalesAmount,
    CAST(soh.TaxAmt * (sod.LineTotal / NULLIF(soh.SubTotal, 0)) AS MONEY) AS TaxAmt,
    CAST(soh.Freight * (sod.LineTotal / NULLIF(soh.SubTotal, 0)) AS MONEY) AS Freight,
    sod.CarrierTrackingNumber,
    soh.PurchaseOrderNumber AS CustomerPONumber,
    CAST(soh.OrderDate AS DATE) AS OrderDate,
    CAST(soh.DueDate AS DATE) AS DueDate,
    CAST(soh.ShipDate AS DATE) AS ShipDate
    --select count(1)
FROM AdventureWorks.Sales.SalesOrderHeader soh
INNER JOIN AdventureWorks.Sales.SalesOrderDetail sod
    ON soh.SalesOrderID = sod.SalesOrderID
INNER JOIN AdventureWorksDW_seerat.dbo.DimProduct p
    ON sod.ProductID = p.ProductAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimCustomer c
    ON soh.CustomerID = c.CustomerAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimPromotion pr
    ON sod.SpecialOfferID = pr.PromotionAlternateKey
LEFT JOIN AdventureWorksDW_seerat.dbo.DimCurrency curr
    ON soh.CurrencyRateID = curr.CurrencyKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimSalesTerritory st
    ON soh.TerritoryID = st.SalesTerritoryAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimDate d1
    ON CAST(soh.OrderDate AS DATE) = d1.FullDateAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimDate d2
    ON CAST(soh.DueDate AS DATE) = d2.FullDateAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimDate d3
    ON CAST(soh.ShipDate AS DATE) = d3.FullDateAlternateKey
WHERE CAST(soh.OrderDate AS DATE) > ISNULL(@Date, '1900-01-01');





 INSERT INTO AdventureWorksDW_seerat.dbo.FactInternetSalesReason (
    SalesOrderNumber,
    SalesOrderLineNumber,
    SalesReasonKey
)
SELECT
    f.SalesOrderNumber,
    f.SalesOrderLineNumber,
    sr.SalesReasonKey
FROM AdventureWorksDW_seerat.dbo.FactInternetSales f
INNER JOIN AdventureWorks.Sales.SalesOrderHeader soh
    ON f.SalesOrderNumber = soh.SalesOrderNumber
INNER JOIN AdventureWorks.Sales.SalesOrderHeaderSalesReason sohsr
    ON soh.SalesOrderID = sohsr.SalesOrderID
INNER JOIN AdventureWorksDW_seerat.dbo.DimSalesReason sr
    ON sohsr.SalesReasonID = sr.SalesReasonAlternateKey
WHERE NOT EXISTS (
    SELECT 1
    FROM AdventureWorksDW_seerat.dbo.FactInternetSalesReason r
    WHERE r.SalesOrderNumber = f.SalesOrderNumber
    AND r.SalesOrderLineNumber = f.SalesOrderLineNumber
    AND r.SalesReasonKey = sr.SalesReasonKey
);





INSERT INTO AdventureWorksDW_seerat.dbo.FactProductInventory (
    ProductKey, DateKey, MovementDate, UnitCost, UnitsIn, UnitsOut, UnitsBalance
)
SELECT
    p.ProductKey,
    d.DateKey,
    CAST(pi.ModifiedDate AS DATE) AS MovementDate,
    MAX(prod.StandardCost) AS UnitCost,
    SUM(pi.Quantity) AS UnitsIn,
    0 AS UnitsOut,
    SUM(pi.Quantity) AS UnitsBalance
FROM AdventureWorks.Production.ProductInventory pi
INNER JOIN AdventureWorks.Production.Product prod
    ON pi.ProductID = prod.ProductID
INNER JOIN AdventureWorksDW_seerat.dbo.DimProduct p
    ON pi.ProductID = p.ProductAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimDate d
    ON CAST(pi.ModifiedDate AS DATE) = d.FullDateAlternateKey
WHERE CAST(pi.ModifiedDate AS DATE) > ISNULL(@Date, '1900-01-01')
GROUP BY p.ProductKey, d.DateKey, CAST(pi.ModifiedDate AS DATE);





INSERT INTO AdventureWorksDW_seerat.dbo.FactResellerSales (
    ProductKey, OrderDateKey, DueDateKey, ShipDateKey, ResellerKey, EmployeeKey,
    PromotionKey, CurrencyKey, SalesTerritoryKey, SalesOrderNumber, SalesOrderLineNumber,
    RevisionNumber, OrderQuantity, UnitPrice, ExtendedAmount, UnitPriceDiscountPct,
    DiscountAmount, ProductStandardCost, TotalProductCost, SalesAmount, TaxAmt,
    Freight, CarrierTrackingNumber, CustomerPONumber, OrderDate, DueDate, ShipDate
)
SELECT
    p.ProductKey,
    d1.DateKey AS OrderDateKey,
    d2.DateKey AS DueDateKey,
    d3.DateKey AS ShipDateKey,
    r.ResellerKey,
    e.EmployeeKey,
    pr.PromotionKey,
    ISNULL(curr.CurrencyKey, 1) AS CurrencyKey,
    st.SalesTerritoryKey,
    soh.SalesOrderNumber,
    CAST(sod.SalesOrderDetailID AS INT) AS SalesOrderLineNumber,
    CAST(soh.RevisionNumber AS INT) AS RevisionNumber,
    sod.OrderQty AS OrderQuantity,
    sod.UnitPrice,
    (sod.OrderQty * sod.UnitPrice) AS ExtendedAmount,
    sod.UnitPriceDiscount AS UnitPriceDiscountPct,
    (sod.OrderQty * sod.UnitPrice * sod.UnitPriceDiscount) AS DiscountAmount,
    p.StandardCost AS ProductStandardCost,
    (sod.OrderQty * p.StandardCost) AS TotalProductCost,
    sod.LineTotal AS SalesAmount,
    CAST(soh.TaxAmt * (sod.LineTotal / NULLIF(soh.SubTotal, 0)) AS MONEY) AS TaxAmt,
    CAST(soh.Freight * (sod.LineTotal / NULLIF(soh.SubTotal, 0)) AS MONEY) AS Freight,
    sod.CarrierTrackingNumber,
    soh.PurchaseOrderNumber AS CustomerPONumber,
    CAST(soh.OrderDate AS DATE) AS OrderDate,
    CAST(soh.DueDate AS DATE) AS DueDate,
    CAST(soh.ShipDate AS DATE) AS ShipDate
  -- select count(*)  
FROM AdventureWorks.Sales.SalesOrderHeader soh
INNER JOIN AdventureWorks.Sales.SalesOrderDetail sod
    ON soh.SalesOrderID = sod.SalesOrderID
INNER JOIN AdventureWorksDW_seerat.dbo.DimProduct p
    ON sod.ProductID = p.ProductAlternateKey
--  Customer -> Store -> AccountNumber -> Reseller
INNER JOIN AdventureWorks.Sales.Customer sc
    ON soh.CustomerID = sc.CustomerID
left JOIN AdventureWorks.Sales.Store s
    ON sc.StoreID = s.BusinessEntityID
left JOIN (
    SELECT StoreID, AccountNumber
    FROM AdventureWorks.Sales.Customer
    WHERE PersonID IS NULL AND StoreID IS NOT NULL
) sc2 ON s.BusinessEntityID = sc2.StoreID
left JOIN AdventureWorksDW_seerat.dbo.DimReseller r
    ON sc2.AccountNumber = r.ResellerAlternateKey
--  Employee LoginID se match
left JOIN AdventureWorks.Sales.SalesPerson sp
    ON soh.SalesPersonID = sp.BusinessEntityID
left JOIN AdventureWorks.HumanResources.Employee emp
    ON sp.BusinessEntityID = emp.BusinessEntityID
left JOIN AdventureWorksDW_seerat.dbo.DimEmployee e
    ON emp.LoginID = e.LoginID
left JOIN AdventureWorksDW_seerat.dbo.DimPromotion pr
    ON sod.SpecialOfferID = pr.PromotionAlternateKey
LEFT JOIN AdventureWorksDW_seerat.dbo.DimCurrency curr
    ON soh.CurrencyRateID = curr.CurrencyKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimSalesTerritory st
    ON soh.TerritoryID = st.SalesTerritoryAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimDate d1
    ON CAST(soh.OrderDate AS DATE) = d1.FullDateAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimDate d2
    ON CAST(soh.DueDate AS DATE) = d2.FullDateAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimDate d3
    ON CAST(soh.ShipDate AS DATE) = d3.FullDateAlternateKey
WHERE soh.OnlineOrderFlag = 0
AND CAST(soh.OrderDate AS DATE) > ISNULL(@Date, '1900-01-01');





INSERT INTO AdventureWorksDW_seerat.dbo.FactSalesQuota (
    EmployeeKey,
    DateKey,
    CalendarYear,
    CalendarQuarter,
    SalesAmountQuota,
    Date
)
SELECT
    e.EmployeeKey,
    d.DateKey,
    d.CalendarYear,
    d.CalendarQuarter,
    ROUND(RAND(CHECKSUM(NEWID())) * 100000 + 5000, 2) AS SalesAmountQuota,
    d.FullDateAlternateKey AS [Date]
FROM AdventureWorksDW_seerat.dbo.DimDate d
CROSS JOIN AdventureWorksDW_seerat.dbo.DimEmployee e
WHERE d.FullDateAlternateKey > ISNULL(@Date, '1900-01-01')
AND d.DayNumberOfMonth = 1
AND d.FullDateAlternateKey BETWEEN '2016-01-01' AND '2016-12-31';





INSERT INTO AdventureWorksDW_seerat.dbo.FactInternetSalesReason (
    SalesOrderNumber,
    SalesOrderLineNumber,
    SalesReasonKey
)
SELECT
    f.SalesOrderNumber,
    f.SalesOrderLineNumber,
    sr.SalesReasonKey
FROM AdventureWorksDW_seerat.dbo.FactInternetSales f
INNER JOIN AdventureWorks.Sales.SalesOrderHeader soh
    ON f.SalesOrderNumber = soh.SalesOrderNumber
INNER JOIN AdventureWorks.Sales.SalesOrderHeaderSalesReason sohsr
    ON soh.SalesOrderID = sohsr.SalesOrderID
INNER JOIN AdventureWorksDW_seerat.dbo.DimSalesReason sr
    ON sohsr.SalesReasonID = sr.SalesReasonAlternateKey
WHERE NOT EXISTS (
    SELECT 1
    FROM AdventureWorksDW_seerat.dbo.FactInternetSalesReason r
    WHERE r.SalesOrderNumber = f.SalesOrderNumber
    AND r.SalesOrderLineNumber = f.SalesOrderLineNumber
    AND r.SalesReasonKey = sr.SalesReasonKey
);





INSERT INTO AdventureWorksDW_seerat.dbo.FactSurveyResponse (
    DateKey,
    CustomerKey,
    ProductCategoryKey,
    EnglishProductCategoryName,
    ProductSubcategoryKey,
    EnglishProductSubcategoryName,
    Date
)
SELECT
    d.DateKey,
    c.CustomerKey,
    pc.ProductCategoryKey,
    pc.EnglishProductCategoryName,
    ps.ProductSubcategoryKey,
    ps.EnglishProductSubcategoryName,
    CAST(soh.OrderDate AS DATE) AS [Date]
  -- select count(*)  
FROM AdventureWorks.Sales.SalesOrderHeader soh
INNER JOIN AdventureWorks.Sales.SalesOrderDetail sod
    ON soh.SalesOrderID = sod.SalesOrderID
INNER JOIN AdventureWorks.Sales.Customer sc
    ON soh.CustomerID = sc.CustomerID
left JOIN AdventureWorksDW_seerat.dbo.DimCustomer c
    ON sc.CustomerID = c.CustomerAlternateKey
INNER JOIN AdventureWorks.Production.Product p
    ON sod.ProductID = p.ProductID
INNER JOIN AdventureWorks.Production.ProductSubcategory psc
    ON p.ProductSubcategoryID = psc.ProductSubcategoryID
INNER JOIN AdventureWorksDW_seerat.dbo.DimProductSubcategory ps
    ON psc.ProductSubcategoryID = ps.ProductSubcategoryAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimProductCategory pc
    ON ps.ProductCategoryKey = pc.ProductCategoryKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimDate d
    ON CAST(soh.OrderDate AS DATE) = d.FullDateAlternateKey
WHERE soh.OnlineOrderFlag = 1
AND CAST(soh.OrderDate AS DATE) > ISNULL(@Date, '1900-01-01');





