USE datn;
GO

IF OBJECT_ID(N'dbo.quatangkem', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.quatangkem (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_quatangkem PRIMARY KEY,
        tenqua NVARCHAR(150) NOT NULL,
        mota NVARCHAR(500) NULL,
        soluongton INT NOT NULL CONSTRAINT DF_quatangkem_soluongton DEFAULT (0),
        giatri INT NOT NULL CONSTRAINT DF_quatangkem_giatri DEFAULT (0),
        donhangtoithieu INT NOT NULL CONSTRAINT DF_quatangkem_donhangtoithieu DEFAULT (0),
        soluongmuatoithieu INT NOT NULL CONSTRAINT DF_quatangkem_soluongmuatoithieu DEFAULT (0),
        ngaybatdau DATE NULL,
        ngayketthuc DATE NULL,
        trangthai BIT NOT NULL CONSTRAINT DF_quatangkem_trangthai DEFAULT (1),
        ngaytao DATETIME NOT NULL CONSTRAINT DF_quatangkem_ngaytao DEFAULT (GETDATE()),
        CONSTRAINT CK_quatangkem_soluongton CHECK (soluongton >= 0),
        CONSTRAINT CK_quatangkem_giatri CHECK (giatri >= 0),
        CONSTRAINT CK_quatangkem_donhangtoithieu CHECK (donhangtoithieu >= 0),
        CONSTRAINT CK_quatangkem_soluongmuatoithieu CHECK (soluongmuatoithieu >= 0),
        CONSTRAINT CK_quatangkem_ngay CHECK (ngaybatdau IS NULL OR ngayketthuc IS NULL OR ngaybatdau <= ngayketthuc)
    );
END;
GO

IF COL_LENGTH(N'dbo.quatangkem', N'soluongmuatoithieu') IS NULL
BEGIN
    ALTER TABLE dbo.quatangkem ADD soluongmuatoithieu INT NOT NULL
        CONSTRAINT DF_quatangkem_soluongmuatoithieu DEFAULT (0);
    ALTER TABLE dbo.quatangkem ADD CONSTRAINT CK_quatangkem_soluongmuatoithieu
        CHECK (soluongmuatoithieu >= 0);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_quatangkem_trangthai_ngay' AND object_id = OBJECT_ID(N'dbo.quatangkem'))
    CREATE INDEX IX_quatangkem_trangthai_ngay ON dbo.quatangkem (trangthai, ngaybatdau, ngayketthuc);
GO

IF OBJECT_ID(N'dbo.donhang_quatangkem', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.donhang_quatangkem (
        id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_donhang_quatangkem PRIMARY KEY,
        madonhang INT NOT NULL,
        idquatang INT NOT NULL,
        tenqua NVARCHAR(150) NOT NULL,
        giatri INT NOT NULL CONSTRAINT DF_donhang_quatangkem_giatri DEFAULT (0),
        ngayxacnhan DATETIME NOT NULL CONSTRAINT DF_donhang_quatangkem_ngayxacnhan DEFAULT (GETDATE()),
        CONSTRAINT UQ_donhang_quatangkem_madonhang UNIQUE (madonhang),
        CONSTRAINT FK_donhang_quatangkem_donhang FOREIGN KEY (madonhang) REFERENCES dbo.donhang(madonhang),
        CONSTRAINT FK_donhang_quatangkem_quatang FOREIGN KEY (idquatang) REFERENCES dbo.quatangkem(id)
    );
END;
GO
