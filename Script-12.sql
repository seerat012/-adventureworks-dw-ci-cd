CREATE PROCEDURE dbo.load_Dim_Sales
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_Dim_Sales' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'Dim_Sales loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_Dim_Sales: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_dimaccount
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
        -- Metadata sy values fetch karo
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_dimaccount' AND IsActive = 1

        SET @StartTime = GETDATE()

        -- Log INSERT transaction se pehle
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;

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
SET identity_INSERT dbo.DimAccount off;
 
        SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimAccount loaded successfully.';

    END TRY
 BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_dimaccount: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_dimcustomersimple
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
        -- Metadata sy values fetch karo
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_dimcustomersimple' AND IsActive = 1

        SET @StartTime = GETDATE()
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()
        begin transaction;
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
SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'dimcustomersimple loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_dimcustomersimple: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_DimDate
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
        -- Metadata sy values fetch karo
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimDate' AND IsActive = 1

        SET @StartTime = GETDATE()

        -- Log INSERT transaction se pehle
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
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

SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimDate loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimDate: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_DimDepartmentGroup
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimDepartmentGroup' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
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

SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimDepartmentGroup loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimDepartmentGroup: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_DimEmployee
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimEmployee' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimEmployee loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimEmployee: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_DimGeography
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimGeography' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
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

SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimGeography loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimGeography: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_DimOrganization
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimOrganization' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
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

SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimOrganization loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimOrganization: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_DimProduct
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimProduct' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimProduct loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimProduct: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_DimProductCategory
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimProductCategory' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimProductCategory loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimProductCategory: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_DimProductSubcategory
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimProductSubcategory' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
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



SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimProductSubcategory loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimProductSubcategory: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_DimPromotion
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimPromotion' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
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



SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimPromotion loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimPromotion: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_DimReseller
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_DimReseller' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'DimReseller loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_DimReseller: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_FactAdditionalInternationalProductDescription
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_FactAdditionalInternationalProductDescription' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
      declare @LastLoadDate DATETIME;
select @LastLoadDate = max(LoadDate)
from AdventureWorksDW_seerat.dbo.FactAdditionalInternationalProductDescription;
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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'FactAdditionalInternationalProductDescription loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_FactAdditionalInternationalProductDescription: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_factcallcenter
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factcallcenter' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
      DECLARE @Date DATETIME;

SELECT @Date = MAX([Date])
FROM AdventureWorksDW_seerat.dbo.FactCallCenter;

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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factcallcenter loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factcallcenter: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_factcurrencyrate
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factcurrencyrate' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
     DECLARE @Date DATETIME;

SELECT @Date = MAX([Date])
FROM AdventureWorksDW_seerat.dbo.FactCurrencyRate;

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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factcurrencyrate loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factcurrencyrate: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_factfinance
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factfinance' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
     DECLARE @Date DATETIME;

SELECT @Date = MAX([Date])
FROM AdventureWorksDW_seerat.dbo.FactFinance;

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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factfinance loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factfinance: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.load_factinternetsales
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factinternetsales' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
    DECLARE @Date DATETIME;

SELECT @Date = MAX(OrderDate)
FROM AdventureWorksDW_seerat.dbo.FactInternetSales;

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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factinternetsales loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factinternetsales: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_factinternetsalesreason
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factinternetsalesreason' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factinternetsalesreason loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factinternetsalesreason: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_factproductinventory
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factproductinventory' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
  DECLARE @Date DATETIME;

SELECT @Date = MAX(MovementDate)
FROM AdventureWorksDW_seerat.dbo.FactProductInventory;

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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factproductinventory loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factproductinventory: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_factresellersales
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factresellersales' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
  DECLARE @Date DATETIME;

SELECT @Date = MAX(OrderDate)
FROM AdventureWorksDW_seerat.dbo.FactResellerSales;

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

SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factresellersales loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factresellersales: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_factsalesquota
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factsalesquota' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
 DECLARE @Date DATETIME;

SELECT @Date = MAX([Date])
FROM AdventureWorksDW_seerat.dbo.FactSalesQuota;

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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factsalesquota loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factsalesquota: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_factsalesreason
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factsalesreason' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factsalesreason loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factsalesreason: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_factsurveyresponse
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_factsurveyresponse' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
 DECLARE @Date DATETIME;

SELECT @Date = MAX([Date])
FROM AdventureWorksDW_seerat.dbo.FactSurveyResponse;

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


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'factsurveyresponse loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_factsurveyresponse: ' + ERROR_MESSAGE();
    END CATCH
END;






CREATE PROCEDURE dbo.load_NewFactCurrencyRate
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ProcessID INT
    DECLARE @ProcessName VARCHAR(100)
    DECLARE @TargetTable VARCHAR(200)
    DECLARE @SourceTable VARCHAR(200)
    DECLARE @StartTime DATETIME
    DECLARE @EndTime DATETIME
    DECLARE @RowsInserted INT
    DECLARE @ErrorMessage VARCHAR(500)

    BEGIN TRY
       
        SELECT 
            @ProcessID = ProcessID,
            @ProcessName = ProcessName,
            @TargetTable = TargetTable,
            @SourceTable = SourceTable
        FROM AdventureWorksDW_seerat.dbo.ETL_Metadata
        WHERE ProcessName = 'load_NewFactCurrencyRate' AND IsActive = 1

        SET @StartTime = GETDATE()

      
        INSERT INTO AdventureWorksDW_seerat.dbo.ETL_Log(ProcessID, ProcessName, TargetTable, SourceTable, StartTime, Status)
        VALUES(@ProcessID, @ProcessName, @TargetTable, @SourceTable, @StartTime, 'running')

        DECLARE @LogID INT = SCOPE_IDENTITY()

        BEGIN TRANSACTION;
       
       
 DECLARE @Date DATETIME;

SELECT @Date = MAX(CurrencyDate)
FROM AdventureWorksDW_seerat.dbo.NewFactCurrencyRate;

INSERT INTO AdventureWorksDW_seerat.dbo.NewFactCurrencyRate (
    AverageRate,
    CurrencyID,
    CurrencyDate,
    EndOfDayRate,
    CurrencyKey,
    DateKey
)
SELECT
    cr.AverageRate,
    cr.FromCurrencyCode AS CurrencyID,
    CAST(cr.CurrencyRateDate AS DATE) AS CurrencyDate,
    cr.EndOfDayRate,
    c.CurrencyKey,
    d.DateKey
  -- select count(*)  
FROM AdventureWorks.Sales.CurrencyRate cr
INNER JOIN AdventureWorksDW_seerat.dbo.DimCurrency c
    ON cr.FromCurrencyCode = c.CurrencyAlternateKey
INNER JOIN AdventureWorksDW_seerat.dbo.DimDate d
    ON CAST(cr.CurrencyRateDate AS DATE) = d.FullDateAlternateKey
WHERE CAST(cr.CurrencyRateDate AS DATE) > ISNULL(@Date, '1900-01-01');


SET @RowsInserted = @@ROWCOUNT
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            RowsInserted = @RowsInserted,
            Status = 'success'
        WHERE ProcessName = @ProcessName and StartTime = @StartTime

        COMMIT TRANSACTION;
        PRINT 'NewFactCurrencyRate loaded successfully.';

    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        SET @ErrorMessage = ERROR_MESSAGE()
        SET @EndTime = GETDATE()

        UPDATE AdventureWorksDW_seerat.dbo.ETL_Log
        SET EndTime = @EndTime,
            Status = 'failed',
            ErrorMessage = @ErrorMessage
        WHERE ProcessName = @ProcessName and StartTime = @StartTime


        PRINT 'Error occurred in load_NewFactCurrencyRate: ' + ERROR_MESSAGE();
    END CATCH
END;





CREATE PROCEDURE dbo.Usp_load_dimcurrency
AS
  BEGIN
      SET nocount ON;
     declare @ProcessID int
     declare @StartTime datetime
     declare @EndTime datetime
     declare @RowsInserted int
     declare @ErrorMessage varchar(500)
     begin try
     
    set @StartTime = GETDATE() 
     insert into AdventureWorksDW_seerat.dbo.ETL_Log(ProcessName, TargetTable, SourceTable, StartTime,Status)
   values('load_dimcurrency', 'AdventureWorksDW_seerat.dbo.DimCurrency', 'AdventureWorks.Sales.Currency', @StartTime,'running')
set @ProcessID = scope_identity()

begin transaction;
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
 

set @RowsInserted = @@RowCount
set @EndTime = GETDATE() 
update AdventureWorksDW_seerat.dbo.ETL_Log
set 
endtime = @EndTime,
RowsInserted = @RowsInserted,
Status = 'success'
where LogID = @ProcessID
COMMIT TRANSACTION; 
          PRINT 'DimCurrency loaded successfully.';
end try
begin catch 
set @ErrorMessage = Error_Message()
set @EndTime = GETDATE()
update AdventureWorksDW_seerat.dbo.ETL_Log
SET 
endtime = @EndTime,
Status = 'failed',
ErrorMessage = @ErrorMessage
where LogID = @ProcessID
if @@Trancount>0
rollback TRANSACTION;
PRINT 'Error occurred in usp_Load_DimCurrency: '
                + Error_message();
end catch
end;







































































































































































































































































