USE datn;
GO

/* Run once on the project SQL Server database before deploying checkout changes. */
IF COL_LENGTH('dbo.donhang', 'phivanchuyen') IS NULL
    ALTER TABLE dbo.donhang ADD phivanchuyen DECIMAL(18,2) NOT NULL
        CONSTRAINT DF_donhang_phivanchuyen DEFAULT (0);
GO

IF COL_LENGTH('dbo.donhang', 'phuongthucvanchuyen') IS NULL
    ALTER TABLE dbo.donhang ADD phuongthucvanchuyen NVARCHAR(30) NOT NULL
        CONSTRAINT DF_donhang_phuongthucvanchuyen DEFAULT (N'STANDARD');
GO
