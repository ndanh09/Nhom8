/* Gmail OTP for password recovery. Idempotent SQL Server migration.
   Existing account identifiers are email strings in separate dangky,
   quantrivien and nhanvienbanhang tables; therefore Email + AccountRole
   are recorded here instead of adding/changing keys on those tables. */
IF OBJECT_ID(N'dbo.OTPLogin', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OTPLogin (
        OTPId BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OTPLogin PRIMARY KEY,
        Email NVARCHAR(100) NOT NULL,
        AccountRole VARCHAR(12) NOT NULL,
        Purpose VARCHAR(20) NOT NULL CONSTRAINT DF_OTPLogin_Purpose DEFAULT ('PASSWORD_RESET'),
        OTPHash VARCHAR(128) NOT NULL,
        CreatedAt DATETIME2(3) NOT NULL,
        ExpiresAt DATETIME2(3) NOT NULL,
        WrongAttempts TINYINT NOT NULL CONSTRAINT DF_OTPLogin_WrongAttempts DEFAULT (0),
        Status TINYINT NOT NULL CONSTRAINT DF_OTPLogin_Status DEFAULT (0),
        UsedAt DATETIME2(3) NULL,
        ClientIP VARCHAR(45) NOT NULL,
        CONSTRAINT CK_OTPLogin_Role CHECK (AccountRole IN ('CUSTOMER','ADMIN','QUANLY','STAFF')),
        CONSTRAINT CK_OTPLogin_Status CHECK (Status IN (0,1,2,3)),
        CONSTRAINT CK_OTPLogin_Attempts CHECK (WrongAttempts BETWEEN 0 AND 5),
        CONSTRAINT CK_OTPLogin_Expiry CHECK (ExpiresAt > CreatedAt)
    );
END;
GO

IF COL_LENGTH(N'dbo.OTPLogin', N'Purpose') IS NULL
    ALTER TABLE dbo.OTPLogin ADD Purpose VARCHAR(20) NOT NULL CONSTRAINT DF_OTPLogin_Purpose DEFAULT ('PASSWORD_RESET');
GO
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'CK_OTPLogin_Purpose')
    ALTER TABLE dbo.OTPLogin DROP CONSTRAINT CK_OTPLogin_Purpose;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'CK_OTPLogin_Purpose')
    ALTER TABLE dbo.OTPLogin ADD CONSTRAINT CK_OTPLogin_Purpose CHECK (Purpose IN ('PASSWORD_RESET','REGISTER'));
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'IX_OTPLogin_Email_CreatedAt')
    CREATE INDEX IX_OTPLogin_Email_CreatedAt ON dbo.OTPLogin(Email, CreatedAt DESC) INCLUDE (Status, AccountRole);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'IX_OTPLogin_IP_CreatedAt')
    CREATE INDEX IX_OTPLogin_IP_CreatedAt ON dbo.OTPLogin(ClientIP, CreatedAt DESC);
GO
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'UX_OTPLogin_OneActivePerAccount')
    DROP INDEX UX_OTPLogin_OneActivePerAccount ON dbo.OTPLogin;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'UX_OTPLogin_OneActivePerPurpose')
    CREATE UNIQUE INDEX UX_OTPLogin_OneActivePerPurpose ON dbo.OTPLogin(Email, AccountRole, Purpose) WHERE Status=0;
GO

/* Status: 0 active, 1 used, 2 expired, 3 invalidated/attempt-locked.
   No account FK is declared: the app authenticates three existing account
   tables with a shared email identifier and their schema must remain intact. */
