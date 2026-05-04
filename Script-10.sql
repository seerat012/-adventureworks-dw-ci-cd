SET IDENTITY_INSERT AdventureWorksDW_seerat.dbo.DimAccount ON;

MERGE INTO AdventureWorksDW_seerat.dbo.DimAccount AS tgt
USING (VALUES
    (1, NULL,  '1',    NULL,  'Balance Sheet',    'Balance Sheet', '+', NULL, 'Currency', NULL),
    (2, 1,     '10',   '1',   'Assets',           'Asset',         '+', NULL, 'Currency', NULL),
    (3, 1,     '20',   '1',   'Liabilities',      'Liability',     '+', NULL, 'Currency', NULL),
    (4, 1,     '30',   '1',   'Owners Equity',    'Equity',        '+', NULL, 'Currency', NULL),
    (5, 2,     '110',  '10',  'Cash',             'Asset',         '+', NULL, 'Currency', NULL),
    (6, 2,     '120',  '10',  'Receivables',      'Asset',         '+', NULL, 'Currency', NULL),
    (7, 3,     '210',  '20',  'Accounts Payable', 'Liability',     '+', NULL, 'Currency', NULL),
    (8, 5,     '1110', '110', 'Petty Cash',       'Asset',         '+', NULL, 'Currency', NULL),
    (9, 5,     '1120', '110', 'Checking Account', 'Asset',         '+', NULL, 'Currency', NULL)
) AS src (AccountKey, ParentAccountKey, AccountCodeAlternateKey, ParentAccountCodeAlternateKey,
          AccountDescription, AccountType, Operator, CustomMembers, ValueType, CustomMemberOptions)

ON tgt.AccountKey = src.AccountKey

WHEN MATCHED THEN
    UPDATE SET
        tgt.ParentAccountKey               = src.ParentAccountKey,
        tgt.AccountCodeAlternateKey        = src.AccountCodeAlternateKey,
        tgt.ParentAccountCodeAlternateKey  = src.ParentAccountCodeAlternateKey,
        tgt.AccountDescription             = src.AccountDescription,
        tgt.AccountType                    = src.AccountType,
        tgt.Operator                       = src.Operator,
        tgt.CustomMembers                  = src.CustomMembers,
        tgt.ValueType                      = src.ValueType,
        tgt.CustomMemberOptions            = src.CustomMemberOptions

WHEN NOT MATCHED THEN
    INSERT (AccountKey, ParentAccountKey, AccountCodeAlternateKey, ParentAccountCodeAlternateKey,
            AccountDescription, AccountType, Operator, CustomMembers, ValueType, CustomMemberOptions)
    VALUES (src.AccountKey, src.ParentAccountKey, src.AccountCodeAlternateKey, src.ParentAccountCodeAlternateKey,
            src.AccountDescription, src.AccountType, src.Operator, src.CustomMembers,
            src.ValueType, src.CustomMemberOptions);

SET IDENTITY_INSERT AdventureWorksDW_seerat.dbo.DimAccount OFF;





MERGE INTO AdventureWorksDW_seerat.dbo.DimCurrency AS tgt 

USING 

AdventureWorks.Sales.Currency AS src 

ON (tgt.CurrencyAlternateKey=src.CurrencyCode)

WHEN MATCHED

THEN UPDATE SET 

tgt.CurrencyAlternateKey=src.CurrencyCode, tgt.CurrencyName=src.Name 

WHEN NOT MATCHED 

THEN INSERT (CurrencyAlternateKey, CurrencyName) 

VALUES 

(src.CurrencyCode, src.Name);





merge into AdventureWorksDW_seerat.dbo.DimCustomer as tgt
using(
select dg.GeographyKey, c.CustomerID, p.Title, p.FirstName, p.MiddleName, p.LastName,
p.NameStyle,vpd.MaritalStatus,p.Suffix, ea.EmailAddress, vpd.Gender,vpd.TotalChildren,
vpd.NumberChildrenAtHome,vpd.Occupation, vpd.HomeOwnerFlag, vpd.NumberCarsOwned,
ha.AddressLine1, oa.AddressLine2,pp.PhoneNumber,vpd.BirthDate, vpd.YearlyIncome,
vpd.Education as EngEdu, vpd.Occupation as EngOccu
--select count(1)
from AdventureWorks.Person.Person p
join AdventureWorks.Sales.Customer c
on p.BusinessEntityID = c.PersonID
left join AdventureWorks.Person.EmailAddress ea
on p.BusinessEntityID = ea.BusinessEntityID
left join AdventureWorks.Person.PersonPhone pp
on p.BusinessEntityID= pp.BusinessEntityID
 --19120
left join AdventureWorks.Person.BusinessEntityAddress as HM
/*HM wly table mn duplication a rhi thi to is query sy check ki .... 
 select count(1),businessentityid,AddressTypeID from AdventureWorks.Person.BusinessEntityAddress 
group by businessentityid,AddressTypeID having count(1)>1 ... phly is query mn 
businessentityid k sath sirf group by kia tha k dkha jye duplication h ya ni 
lkn phr thi to phr dkha k r kon sa col h jis mn unique values ho skti hn 
phr addresstypeID ko dkha to us mn duplication ni thi ... 
phr ino dno ko group by kia r duplication remove ho gae*/
on HM.BusinessEntityID=p.BusinessEntityID AND hm.addresstypeid=2
/* ab hmn 2 offices ka data chahiye tha data mn to ek table ko 2 alias dy dye ek hm r dsra ofc
... hm home address tha to uski id dkhi wo 2 thi r office wly ki 3 thi .. to lga di 
r left join mn jo and ata h wo condition hti h  */
left join AdventureWorks.Person.Address ha
on hm.AddressID = ha.AddressID
left join AdventureWorks.Person.BusinessEntityAddress as ofc
on ofc.BusinessEntityID=p.BusinessEntityID AND ofc.addresstypeid=3
left join AdventureWorks.Person.Address oa
on ofc.AddressID = oa.AddressID
-- 19120
left join (select distinct geographykey, City, PostalCode
from AdventureWorksDW_seerat.dbo.DimGeography)as dg
/* in mn b duplication a rhi thi to koi r rasta ni tha jsy upr tha k duplication remove ki jye is liay jo col 
chahiye thy un pr distinct lga dia .. to thk ho gae*/
on oa.postalcode =dg.PostalCode
and oa.City= dg.City
left join AdventureWorks.Sales.vPersonDemographics vpd
on vpd.BusinessEntityID = p.BusinessEntityID) as src
on tgt.CustomerAlternateKey = src.CustomerID
when matched then 
update set tgt.EmailAddress = src.EmailAddress,
tgt.Phone = src.PhoneNumber
when not matched then 
insert(GeographyKey, CustomerAlternateKey,Title,FirstName, MiddleName,
LastName, NameStyle, BirthDate, MaritalStatus, Suffix, Gender, EmailAddress, YearlyIncome,
TotalChildren, NumberChildrenAtHome, EnglishEducation, SpanishEducation, FrenchEducation,
EnglishOccupation, SpanishOccupation, FrenchOccupation, HouseOwnerFlag, NumberCarsOwned,
AddressLine1, AddressLine2, Phone, DateFirstPurchase, CommuteDistance)
values(src.GeographyKey,src.CustomerID, src.Title, src.FirstName, src.MiddleName, src.LastName, src.NameStyle,
src.BirthDate, src.MaritalStatus,src.Suffix, src.Gender, src.EmailAddress, TRY_CAST(src.YearlyIncome AS MONEY), src.TotalChildren,
src.NumberChildrenAtHome, src.EngEdu, 
NULL,NULL, src.EngOccu, NULL, NULL, src.HomeOwnerFlag, src.NumberCarsOwned, src.AddressLine1,
src.AddressLine2,src.PhoneNumber, NULL, NULL);





merge into AdventureWorksDW_seerat.dbo.DimCustomerSimple as tgt
using(select 
distinct c.CustomerID, dc.FirstName+' '+dc.LastName as CusName, a.City, dc.CustomerKey
--select distinct
from AdventureWorks.Person.Address a
join AdventureWorks.Person.BusinessEntityAddress bea
on a.AddressID = bea.AddressID and bea.addresstypeid=2
join AdventureWorks.Person.Person p
on p.BusinessEntityID = bea.BusinessEntityID
join AdventureWorks.Sales.Customer c
on p.BusinessEntityID = c.PersonID
join AdventureWorksDW_seerat.dbo.DimCustomer dc
on c.CustomerID =dc.CustomerAlternateKey
) as src
on tgt.CustomerID = src.CustomerID
when matched then 
update set tgt.City = src.City,
tgt.CustomerName = src.CusName
when not matched then 
insert (CustomerID, CustomerName, City, LoadDate)
values(src.CustomerID, src.CusName, src.City,GetDate());





MERGE INTO AdventureWorksDW_seerat.dbo.DimDate AS tgt
USING (
    SELECT
        CONVERT(INT, CONVERT(CHAR(8), d.DateValue, 112)) AS DateKey, -- YYYYMMDD
        d.DateValue AS FullDateAlternateKey,
        DATEPART(WEEKDAY, d.DateValue) AS DayNumberOfWeek,
        DATENAME(WEEKDAY, d.DateValue) AS EnglishDayNameOfWeek,
        FORMAT(d.DateValue, 'dddd', 'es-ES') AS SpanishDayNameOfWeek,
        FORMAT(d.DateValue, 'dddd', 'fr-FR') AS FrenchDayNameOfWeek,
        DAY(d.DateValue) AS DayNumberOfMonth,
        DATEPART(DAYOFYEAR, d.DateValue) AS DayNumberOfYear,
        DATEPART(WEEK, d.DateValue) AS WeekNumberOfYear,
        DATENAME(MONTH, d.DateValue) AS EnglishMonthName,
        FORMAT(d.DateValue, 'MMMM', 'es-ES') AS SpanishMonthName,
        FORMAT(d.DateValue, 'MMMM', 'fr-FR') AS FrenchMonthName,
        MONTH(d.DateValue) AS MonthNumberOfYear,
        DATEPART(QUARTER, d.DateValue) AS CalendarQuarter,
        YEAR(d.DateValue) AS CalendarYear,
        CASE WHEN DATEPART(QUARTER, d.DateValue) IN (1,2) THEN 1 ELSE 2 END AS CalendarSemester,
        DATEPART(QUARTER, d.DateValue) AS FiscalQuarter,  -- same as calendar for simplicity
        YEAR(d.DateValue) AS FiscalYear,
        CASE WHEN DATEPART(QUARTER, d.DateValue) IN (1,2) THEN 1 ELSE 2 END AS FiscalSemester
    FROM (
        -- Generate a date range: 2010-01-01 to 2030-12-31
        SELECT DATEADD(DAY, n, '2010-01-01') AS DateValue
        FROM (SELECT TOP (DATEDIFF(DAY, '2010-01-01', '2030-12-31') + 1) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) -1 AS n
              FROM master..spt_values) AS x
    ) AS d
) AS src
ON tgt.DateKey = src.DateKey
WHEN MATCHED THEN 
    UPDATE SET
        tgt.FullDateAlternateKey = src.FullDateAlternateKey,
        tgt.DayNumberOfWeek = src.DayNumberOfWeek,
        tgt.EnglishDayNameOfWeek = src.EnglishDayNameOfWeek,
        tgt.SpanishDayNameOfWeek = src.SpanishDayNameOfWeek,
        tgt.FrenchDayNameOfWeek = src.FrenchDayNameOfWeek,
        tgt.DayNumberOfMonth = src.DayNumberOfMonth,
        tgt.DayNumberOfYear = src.DayNumberOfYear,
        tgt.WeekNumberOfYear = src.WeekNumberOfYear,
        tgt.EnglishMonthName = src.EnglishMonthName,
        tgt.SpanishMonthName = src.SpanishMonthName,
        tgt.FrenchMonthName = src.FrenchMonthName,
        tgt.MonthNumberOfYear = src.MonthNumberOfYear,
        tgt.CalendarQuarter = src.CalendarQuarter,
        tgt.CalendarYear = src.CalendarYear,
        tgt.CalendarSemester = src.CalendarSemester,
        tgt.FiscalQuarter = src.FiscalQuarter,
        tgt.FiscalYear = src.FiscalYear,
        tgt.FiscalSemester = src.FiscalSemester
WHEN NOT MATCHED THEN
    INSERT (
        DateKey, FullDateAlternateKey, DayNumberOfWeek, EnglishDayNameOfWeek, SpanishDayNameOfWeek,
        FrenchDayNameOfWeek, DayNumberOfMonth, DayNumberOfYear, WeekNumberOfYear, EnglishMonthName,
        SpanishMonthName, FrenchMonthName, MonthNumberOfYear, CalendarQuarter, CalendarYear, CalendarSemester,
        FiscalQuarter, FiscalYear, FiscalSemester
    )
    VALUES (
        src.DateKey, src.FullDateAlternateKey, src.DayNumberOfWeek, src.EnglishDayNameOfWeek, src.SpanishDayNameOfWeek,
        src.FrenchDayNameOfWeek, src.DayNumberOfMonth, src.DayNumberOfYear, src.WeekNumberOfYear, src.EnglishMonthName,
        src.SpanishMonthName, src.FrenchMonthName, src.MonthNumberOfYear, src.CalendarQuarter, src.CalendarYear, src.CalendarSemester,
        src.FiscalQuarter, src.FiscalYear, src.FiscalSemester
    );
    
   
   
   
   
   merge into AdventureWorksDW_seerat.dbo.DimDepartmentGroup as tgt
using(
select d.DepartmentID as ParentDepGrKey, d.GroupName
from AdventureWorks.HumanResources.Department d
) as src
on tgt.ParentDepartmentGroupKey = src.ParentDepGrKey
when matched then 
update set tgt.DepartmentGroupName = src.GroupName
when not matched THEN 
insert(ParentDepartmentGroupKey, DepartmentGroupName)
values(src.ParentDepGrKey, src.GroupName);





merge into AdventureWorksDW_seerat.dbo.DimEmployee as tgt
using(
select e.BusinessEntityID as PAK, e.NationalIDNumber as EmpNatIDAK, dst.SalesTerritoryKey,
p.FirstName, p.MiddleName, p.LastName , p.NameStyle, p.Title, e.HireDate, e.BirthDate,e.LoginID,
ea.EmailAddress, pp.PhoneNumber,e.MaritalStatus , e.SalariedFlag,
vpd.Gender, eph.Rate, e.CurrentFlag,d.Name as DepName, edh.StartDate, e.VacationHours , edh.EndDate,
e.SickLeaveHours, eph.PayFrequency, case when edh.EndDate is not null then 'active' else 'inactive' end as Status,
case when sp.BusinessEntityID is not null then 1 else 0 end as SalesPersonFlag
--select count(1)
FROM AdventureWorks.HumanResources.Employee e
LEFT JOIN AdventureWorks.Person.Person p
    ON e.BusinessEntityID = p.BusinessEntityID
LEFT JOIN (
    SELECT BusinessEntityID, DepartmentID, StartDate, EndDate,
           ROW_NUMBER() OVER (PARTITION BY BusinessEntityID ORDER BY StartDate DESC) AS rn
    FROM AdventureWorks.HumanResources.EmployeeDepartmentHistory
) edh ON e.BusinessEntityID = edh.BusinessEntityID AND edh.rn = 1
left join AdventureWorks.Person.EmailAddress ea
on p.BusinessEntityID = ea.BusinessEntityID
LEFT JOIN AdventureWorks.HumanResources.Department d
    ON edh.DepartmentID = d.DepartmentID
left join AdventureWorks.Sales.vPersonDemographics vpd
on p.BusinessEntityID = vpd.BusinessEntityID
LEFT JOIN (
    SELECT BusinessEntityID, Rate, PayFrequency,
           ROW_NUMBER() OVER (PARTITION BY BusinessEntityID ORDER BY RateChangeDate DESC) AS rn
    FROM AdventureWorks.HumanResources.EmployeePayHistory
) eph ON e.BusinessEntityID = eph.BusinessEntityID AND eph.rn = 1
LEFT JOIN AdventureWorks.Sales.SalesPerson sp
    ON e.BusinessEntityID = sp.BusinessEntityID
LEFT JOIN AdventureWorksDW_seerat.dbo.DimSalesTerritory dst
    ON sp.TerritoryID = dst.SalesTerritoryAlternateKey
LEFT JOIN AdventureWorks.Person.PersonPhone pp
    ON e.BusinessEntityID = pp.BusinessEntityID
) as src
on tgt.LoginID = src.LoginID
when matched then 
update set tgt.EmailAddress = src.EmailAddress,
tgt.BaseRate = src.Rate
when not matched then 
insert(ParentEmployeeKey, EmployeeNationalIDAlternateKey, ParentEmployeeNationalIDAlternateKey, SalesTerritoryKey,
FirstName, LastName, MiddleName, NameStyle, Title, HireDate, BirthDate, LoginID, EmailAddress,
Phone, MaritalStatus, EmergencyContactName, EmergencyContactPhone, SalariedFlag, Gender, PayFrequency,
BaseRate, VacationHours, SickLeaveHours, CurrentFlag, SalesPersonFlag,
DepartmentName, StartDate, EndDate, Status, EmployeePhoto)
values(null, src.EmpNatIDAK,NULL, src.SalesTerritoryKey, src.FirstName, src.LastName, src.MiddleName,
src.NameStyle, src.Title, src.HireDate, src.BirthDate,src.LoginID, src.EmailAddress, src.PhoneNumber,src.MaritalStatus,
NULL, NULL, src.SalariedFlag, src.Gender, src.PayFrequency, src.Rate, src.VacationHours ,
src.SickLeaveHours, src.CurrentFlag, src.SalesPersonFlag, src.DepName, src.StartDate, src.EndDate,
src.Status, NULL);





MERGE INTO AdventureWorksDW_seerat.dbo.DimGeography AS tgt
USING (
    SELECT DISTINCT
        a.City, sp.StateProvinceCode, sp.Name, cr.CountryRegionCode, 
        cr.Name AS EngCountryRN, a.PostalCode, dst.SalesTerritoryKey
    FROM AdventureWorks.Person.Address AS a
    JOIN AdventureWorks.Person.StateProvince AS sp
        ON a.StateProvinceID = sp.StateProvinceID
    JOIN AdventureWorks.Person.CountryRegion AS cr
        ON cr.CountryRegionCode = sp.CountryRegionCode
    JOIN AdventureWorksDW_seerat.dbo.DimSalesTerritory AS dst
        ON dst.SalesTerritoryKey = sp.TerritoryID
) AS src
ON tgt.city=src.city and tgt.CountryRegionCode=src.CountryRegionCode and
tgt.PostalCode = src.PostalCode
AND tgt.StateProvinceCode = src.StateProvinceCode

/*select count(1),city,StateProvinceCode,PostalCode,CountryRegionCode from (
 SELECT DISTINCT
        a.City, sp.StateProvinceCode, sp.Name, cr.CountryRegionCode, 
        cr.Name AS EngCountryRN, a.PostalCode, dst.SalesTerritoryKey
    FROM AdventureWorks.Person.Address AS a
    JOIN AdventureWorks.Person.StateProvince AS sp
        ON a.StateProvinceID = sp.StateProvinceID
    JOIN AdventureWorks.Person.CountryRegion AS cr
        ON cr.CountryRegionCode = sp.CountryRegionCode
    JOIN AdventureWorksDW_seerat.dbo.DimSalesTerritory AS dst
        ON dst.SalesTerritoryKey = sp.TerritoryID) aa
        group by city,StateProvinceCode,PostalCode,CountryRegionCode
        having count(1)>1 .... aisy duplication remove ki h ku k phly on mn sirf 2 conditions thi
        r ab 4 hn */

WHEN MATCHED THEN
    UPDATE SET tgt.City = src.City
WHEN NOT MATCHED THEN
    INSERT (City, StateProvinceCode, StateProvinceName, CountryRegionCode, EnglishCountryRegionName,
            SpanishCountryRegionName, FrenchCountryRegionName, PostalCode, SalesTerritoryKey, IpAddressLocator)
    VALUES (src.City, src.StateProvinceCode, src.Name, src.CountryRegionCode, src.EngCountryRN, 
            'unknown', 'unknown', src.PostalCode, src.SalesTerritoryKey, '-1');
           
           
           
           
           
MERGE INTO AdventureWorksDW_seerat.dbo.DimOrganization AS tgt
USING
(SELECT d.DepartmentID as pok, d.Name as orgn, dc.CurrencyKey as ck 
FROM AdventureWorks.HumanResources.Department d
LEFT JOIN AdventureWorksDW_seerat.dbo.DimCurrency dc 
ON dc.CurrencyAlternateKey = 'USD') AS src
on tgt.parentorganizationkey = src.pok
WHEN MATCHED
THEN UPDATE SET tgt.parentorganizationkey = src.pok, tgt.percentageofownership = 100/17, tgt.organizationname = src.orgn, tgt.currencykey = src.ck
WHEN NOT MATCHED
THEN INSERT 
(parentorganizationkey, percentageofownership, organizationname, currencykey)
VALUES 
(src.pok, 100/17, src.orgn, src.ck);





MERGE INTO AdventureWorksDW_seerat.dbo.DimProduct AS tgt
USING (
    SELECT 
        p.ProductID AS ProAltKey,
        dps.ProductSubcategoryKey AS ProSubKey,
        p.WeightUnitMeasureCode,
        p.SizeUnitMeasureCode,
        p.Name AS ProductName,
        p.StandardCost,
        p.FinishedGoodsFlag,
        p.Color,
        p.SafetyStockLevel,
        p.ReorderPoint,
        p.ListPrice,
        p.Size,
        p.Weight,
        p.DaysToManufacture,
        p.ProductLine,
        p.Class,
        p.Style,
        pm.Name AS ModelName,
        pp.LargePhoto,
        p.SellStartDate,
        p.SellEndDate,
        1 AS Status
    FROM AdventureWorks.Production.Product AS p
    LEFT JOIN AdventureWorksDW_seerat.dbo.DimProductSubcategory AS dps 
        ON p.ProductSubcategoryID = dps.ProductSubcategoryAlternateKey  
    LEFT JOIN AdventureWorks.Production.ProductModel pm 
        ON p.ProductModelID = pm.ProductModelID
    LEFT JOIN AdventureWorks.Production.ProductProductPhoto ppp 
        ON p.ProductID = ppp.ProductID                                  
    LEFT JOIN AdventureWorks.Production.ProductPhoto AS pp 
        ON ppp.ProductPhotoID = pp.ProductPhotoID                        
) AS src
ON tgt.ProductAlternateKey = src.ProAltKey                               

WHEN MATCHED THEN
    UPDATE SET 
        tgt.StandardCost = src.StandardCost,
        tgt.ListPrice = isnull(src.ListPrice, 'unknown'),
        tgt.Color = isnull(src.Color,'unknown'),
        tgt.[Size] = isnull(src.Size, 'unknown'),
        tgt.Weight = isnull(src.Weight, 0),
        tgt.ProductLine = isnull(src.ProductLine, 'unknown'),
        tgt.ModelName = isnull(src.ModelName, 'unknown'),
        tgt.Status = isnull(src.Status, 'unknown')

WHEN NOT MATCHED THEN
    INSERT (
        ProductAlternateKey, ProductSubcategoryKey, WeightUnitMeasureCode, 
        SizeUnitMeasureCode, EnglishProductName, SpanishProductName, FrenchProductName, 
        StandardCost, FinishedGoodsFlag, Color, SafetyStockLevel, ReorderPoint, 
        ListPrice, Size, SizeRange, Weight, DaysToManufacture, ProductLine, 
        DealerPrice, Class, Style, ModelName, LargePhoto, EnglishDescription, 
        FrenchDescription, ChineseDescription, ArabicDescription, HebrewDescription, 
        ThaiDescription, GermanDescription, JapaneseDescription, TurkishDescription, 
        StartDate, EndDate, Status
    )
    VALUES (
        src.ProAltKey, src.ProSubKey, src.WeightUnitMeasureCode,
        src.SizeUnitMeasureCode, ISNULL(src.ProductName, 'Unknown'), 'Unknown', 'Unknown',
        src.StandardCost, src.FinishedGoodsFlag, ISNULL(src.Color, 'Unknown'), 
        src.SafetyStockLevel, src.ReorderPoint, src.ListPrice, 
        ISNULL(src.Size, 'Unknown'), NULL, ISNULL(src.Weight, 0), 
        src.DaysToManufacture, ISNULL(src.ProductLine, 'Unknown'),
        NULL, src.Class, src.Style, ISNULL(src.ModelName, 'Unknown'), 
        src.LargePhoto, 'Unknown', 'Unknown', 'Unknown', 'Unknown', 'Unknown', 
        'Unknown', 'Unknown', 'Unknown', 'Unknown',
        src.SellStartDate, src.SellEndDate, src.Status
    );

   
   
   
   
merge into AdventureWorksDW_seerat.dbo.DimProductCategory as tgt
using(
select pc.ProductCategoryID as ProCatAltKey, pc.Name as EngProCatName
from AdventureWorks.Production.ProductCategory pc
) as src
on tgt.ProductCategoryAlternateKey = src.ProCatAltKey
when matched then 
update set tgt.EnglishProductCategoryName = isnull(src.EngProCatName, 'unknown')
when not matched then 
insert(ProductCategoryAlternateKey, EnglishProductCategoryName, SpanishProductCategoryName,
FrenchProductCategoryName)
values(src.ProCatAltKey, src.EngProCatName, 'unknown', 'unknown');





merge into AdventureWorksDW_seerat.dbo.DimProductSubcategory as tgt
using(
select ps.ProductSubcategoryID as PSAK, ps.Name as EPSN, dpc.ProductCategoryKey
from AdventureWorks.Production.ProductSubcategory as ps
join AdventureWorksDW_seerat.dbo.DimProductCategory dpc
on ps.ProductCategoryID = dpc.ProductCategoryKey
) as src
on tgt.ProductSubcategoryAlternateKey = src.PSAK
when matched then 
update set tgt.EnglishProductSubcategoryName = isnull(src.EPSN, 'unknown')
when not matched then
insert(ProductSubcategoryAlternateKey, EnglishProductSubcategoryName, SpanishProductSubcategoryName,
FrenchProductSubcategoryName, ProductCategoryKey)
values(src.PSAK, src.EPSN, 'unknown', 'unknown', src.ProductCategoryKey);





merge into AdventureWorksDW_seerat.dbo.DimPromotion as tgt
using(
select so.SpecialOfferID as PAK, so.[Type] as EPT, so.Category as EPC, so.DiscountPct, so.StartDate,
so.EndDate, so.MinQty, so.MaxQty
from AdventureWorks.Sales.SpecialOffer as so
) as src
on tgt.PromotionAlternateKey = src.PAK
when matched then 
update set tgt.DiscountPct = isnull(src.DiscountPct,null)
when not matched then 
insert(PromotionAlternateKey, EnglishPromotionName, SpanishPromotionName,FrenchPromotionName,
DiscountPct, EnglishPromotionType, SpanishPromotionType, FrenchPromotionType, EnglishPromotionCategory,
SpanishPromotionCategory, FrenchPromotionCategory, StartDate, EndDate, MinQty, MaxQty)
values(src.PAK, 'unknown', 'unknown','unknown', src.DiscountPct, src.EPT, 'unknown', 'unknown', src.EPC,
'unknown', 'unknown', src.StartDate, src.EndDate, src.MinQty, src.MaxQty);





MERGE INTO AdventureWorksDW_seerat.dbo.DimReseller AS tgt

USING (

    SELECT * FROM (

        SELECT 

            c.AccountNumber AS ResellerAlternateKey,

            dg.GeographyKey,

            pp.PhoneNumber AS Phone,

            s.Demographics.value('declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey"; (/ns:StoreSurvey/ns:BusinessType)[1]', 'nvarchar(20)') AS BusinessType,

            s.Name AS ResellerName,

            s.Demographics.value('declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey"; (/ns:StoreSurvey/ns:NumberEmployees)[1]', 'int') AS NumberEmployees,

            CAST(NULL AS nvarchar(20)) AS OrderFrequency,

            CAST(NULL AS nvarchar(20)) AS OrderMonth,

            CAST(NULL AS int) AS MinPaymentType,

            CAST(NULL AS money) AS MinPaymentAmount,

            YEAR(oh.FirstOrder) AS FirstOrderYear,

            YEAR(oh.LastOrder) AS LastOrderYear,

            s.Demographics.value('declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey"; (/ns:StoreSurvey/ns:Specialty)[1]', 'nvarchar(50)') AS ProductLine,

            addr.AddressLine1,

            addr.AddressLine2,

            s.Demographics.value('declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey"; (/ns:StoreSurvey/ns:AnnualSales)[1]', 'money') AS AnnualSales,

            s.Demographics.value('declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey"; (/ns:StoreSurvey/ns:BankName)[1]', 'nvarchar(50)') AS BankName,

            s.Demographics.value('declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey"; (/ns:StoreSurvey/ns:AnnualRevenue)[1]', 'money') AS AnnualRevenue,

            s.Demographics.value('declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey"; (/ns:StoreSurvey/ns:YearOpened)[1]', 'int') AS YearOpened,

            ROW_NUMBER() OVER(PARTITION BY c.AccountNumber ORDER BY addr.AddressID DESC) AS RowNum

        FROM AdventureWorks.Sales.Customer c                              

        INNER JOIN AdventureWorks.Sales.Store s                           
            ON c.StoreID = s.BusinessEntityID

        LEFT JOIN AdventureWorks.Person.PersonPhone pp                    
            ON s.BusinessEntityID = pp.BusinessEntityID

        LEFT JOIN AdventureWorks.Person.BusinessEntityAddress bea        
            ON s.BusinessEntityID = bea.BusinessEntityID

        LEFT JOIN AdventureWorks.Person.Address addr                      
            ON bea.AddressID = addr.AddressID

        LEFT JOIN AdventureWorksDW_seerat.dbo.DimGeography dg              
            ON addr.PostalCode = dg.PostalCode AND addr.City = dg.City

        LEFT JOIN (
            SELECT CustomerID, MIN(OrderDate) AS FirstOrder, MAX(OrderDate) AS LastOrder
            FROM AdventureWorks.Sales.SalesOrderHeader                   
            GROUP BY CustomerID
        ) oh ON c.CustomerID = oh.CustomerID

        WHERE c.StoreID IS NOT NULL

    ) AS InnerSrc

    WHERE RowNum = 1

) AS src

ON (tgt.ResellerAlternateKey = src.ResellerAlternateKey)

WHEN MATCHED THEN
    UPDATE SET 
        tgt.GeographyKey     = src.GeographyKey,
        tgt.Phone            = src.Phone,
        tgt.BusinessType     = src.BusinessType,
        tgt.ResellerName     = src.ResellerName,
        tgt.NumberEmployees  = src.NumberEmployees,
        tgt.OrderFrequency   = src.OrderFrequency,
        tgt.OrderMonth       = src.OrderMonth,
        tgt.FirstOrderYear   = src.FirstOrderYear,
        tgt.LastOrderYear    = src.LastOrderYear,
        tgt.ProductLine      = src.ProductLine,
        tgt.AddressLine1     = src.AddressLine1,
        tgt.AddressLine2     = src.AddressLine2,
        tgt.AnnualSales      = src.AnnualSales,
        tgt.BankName         = src.BankName,
        tgt.MinPaymentType   = src.MinPaymentType,
        tgt.MinPaymentAmount = src.MinPaymentAmount,
        tgt.AnnualRevenue    = src.AnnualRevenue,
        tgt.YearOpened       = src.YearOpened

WHEN NOT MATCHED THEN
    INSERT (
        GeographyKey, ResellerAlternateKey, Phone, BusinessType, ResellerName, 
        NumberEmployees, OrderFrequency, OrderMonth, FirstOrderYear, LastOrderYear, 
        ProductLine, AddressLine1, AddressLine2, AnnualSales, BankName, 
        MinPaymentType, MinPaymentAmount, AnnualRevenue, YearOpened
    )
    VALUES (
        src.GeographyKey, src.ResellerAlternateKey, src.Phone, src.BusinessType, src.ResellerName, 
        src.NumberEmployees, src.OrderFrequency, src.OrderMonth, src.FirstOrderYear, src.LastOrderYear, 
        src.ProductLine, src.AddressLine1, src.AddressLine2, src.AnnualSales, src.BankName, 
        src.MinPaymentType, src.MinPaymentAmount, src.AnnualRevenue, src.YearOpened
    );

   

   
   
 MERGE INTO AdventureWorksDW_seerat.dbo.Dim_Sales AS tgt
USING (
    SELECT
        sod.SalesOrderDetailID AS SourceID,
        sod.ProductID,
        sod.LineTotal AS SaleAmount,
        ABS(CHECKSUM(NEWID())) % 1000 AS BatchID
    FROM AdventureWorks.Sales.SalesOrderDetail sod
) AS src
ON tgt.SourceID = src.SourceID

WHEN MATCHED THEN
    UPDATE SET
        tgt.SaleAmount = isnull(src.SaleAmount, null),
        tgt.BatchID = src.BatchID

WHEN NOT MATCHED THEN
    INSERT (
        SourceID,
        ProductID,
        SaleAmount,
        BatchID
    )
    VALUES (
        src.SourceID,
        src.ProductID,
        src.SaleAmount,
        src.BatchID
    );

   
   
   
   
   
            
           
           
           
           
           