CREATE TABLE AdventureWorksDW_seerat.dbo.ETL_BatchLog (
	BatchID int IDENTITY(1,1) NOT NULL,
	ProcessID int NOT NULL,
	StartRow int NOT NULL,
	EndRow int NOT NULL,
	RowsInserted int NULL,
	Status varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	ErrorMessage varchar(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	LoggedAt datetime DEFAULT getdate() NOT NULL,
	CONSTRAINT PK__ETL_Batc__5D55CE38990944DF PRIMARY KEY (BatchID)
);





CREATE TABLE AdventureWorksDW_seerat.dbo.ETL_Log (
	LogID int IDENTITY(1,1) NOT NULL,
	ProcessID int NULL,
	ProcessName varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	TargetTable varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SourceTable varchar(200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	StartTime datetime NULL,
	EndTime datetime NULL,
	RowsInserted int NULL,
	Status varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ErrorMessage varchar(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	CONSTRAINT PK__ETL_Log__5E5499A860ACFB71 PRIMARY KEY (LogID)
);






CREATE TABLE AdventureWorksDW_seerat.dbo.ETL_Metadata (
	ProcessID int IDENTITY(1,1) NOT NULL,
	ProcessName varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	TargetTable varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	SourceTable varchar(200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	IsActive bit DEFAULT 1 NULL,
	CreatedDate datetime DEFAULT getdate() NULL,
	CONSTRAINT PK__ETL_Meta__1B39A976D106FEE7 PRIMARY KEY (ProcessID)
);