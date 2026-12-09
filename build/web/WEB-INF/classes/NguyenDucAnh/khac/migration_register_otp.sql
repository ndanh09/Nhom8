/*
  OTP registration support and database uniqueness for dangky.email.
  Run this migration after migration_otp_login.sql.
*/
IF OBJECT_ID(N'dbo.OTPLogin', N'U') IS NOT NULL
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM sys.check_constraints
        WHERE parent_object_id=OBJECT_ID(N'dbo.OTPLogin') AND name=N'CK_OTPLogin_Purpose'
    )
        ALTER TABLE dbo.OTPLogin ADD CONSTRAINT CK_OTPLogin_Purpose
        CHECK (Purpose IN ('PASSWORD_RESET','REGISTER'));
END;
GO

IF OBJECT_ID(N'dbo.dangky', N'U') IS NOT NULL
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.dangky
        WHERE email IS NOT NULL
        GROUP BY LOWER(LTRIM(RTRIM(email)))
        HAVING COUNT(*) > 1
    )
    BEGIN
        IF NOT EXISTS (
            SELECT 1 FROM sys.indexes
            WHERE object_id=OBJECT_ID(N'dbo.dangky')
              AND (name=N'UX_dangky_Email' OR is_unique=1)
              AND index_id>0
        )
            CREATE UNIQUE INDEX UX_dangky_Email ON dbo.dangky(email);
    END;
END;
GO
