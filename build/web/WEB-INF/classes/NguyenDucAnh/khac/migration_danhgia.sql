-- Migration for product reviews: one review per customer/product/order.
-- Run against the existing datn database. Safe to rerun.
USE datn;
GO

IF OBJECT_ID('dbo.danhgia', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.danhgia (
        madanhgia INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_danhgia PRIMARY KEY,
        makhachhang NVARCHAR(100) NOT NULL,
        magoc VARCHAR(50) NOT NULL,
        madonhang INT NULL,
        sosao INT NULL,
        noidung NVARCHAR(MAX) NULL,
        trangthai BIT NOT NULL CONSTRAINT DF_danhgia_trangthai DEFAULT 1,
        ngaydanhgia DATETIME NOT NULL CONSTRAINT DF_danhgia_ngay DEFAULT GETDATE(),
        CONSTRAINT CK_danhgia_sosao CHECK (sosao IS NULL OR sosao BETWEEN 1 AND 5),
        CONSTRAINT CK_danhgia_co_noidung CHECK (sosao IS NOT NULL OR NULLIF(LTRIM(RTRIM(noidung)), '') IS NOT NULL),
        CONSTRAINT FK_danhgia_dangky FOREIGN KEY (makhachhang) REFERENCES dbo.dangky(email) ON DELETE CASCADE
    );
END
GO

-- Add the order identity when upgrading an existing installation.
IF COL_LENGTH('dbo.danhgia', 'madonhang') IS NULL
    ALTER TABLE dbo.danhgia ADD madonhang INT NULL;
GO

-- Old reviews had no order identity. Attach each to a matching delivered order
-- where possible; preserve rows with no matching order as legacy (NULL).
IF EXISTS (SELECT 1 FROM dbo.danhgia WHERE madonhang IS NULL)
BEGIN
    UPDATE d SET madonhang = x.madonhang
    FROM dbo.danhgia d
    CROSS APPLY (
        SELECT TOP 1 t.madonhang
        FROM dbo.trangthai t
        JOIN dbo.nguoiban n ON n.masanpham = t.masanpham
        WHERE t.makhachhang = d.makhachhang AND n.magoc = d.magoc
        ORDER BY CASE WHEN t.tinhtrang = 2 THEN 0 ELSE 1 END, t.madonhang DESC
    ) x
    WHERE d.madonhang IS NULL;
END
GO

-- Replace the former customer+product uniqueness rule with customer+product+order.
IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = 'UQ_danhgia_khach_sanpham' AND parent_object_id = OBJECT_ID('dbo.danhgia'))
    ALTER TABLE dbo.danhgia DROP CONSTRAINT UQ_danhgia_khach_sanpham;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_danhgia_donhang' AND parent_object_id = OBJECT_ID('dbo.danhgia'))
    ALTER TABLE dbo.danhgia ADD CONSTRAINT FK_danhgia_donhang FOREIGN KEY (madonhang) REFERENCES dbo.donhang(madonhang);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_danhgia_khach_magoc_donhang' AND object_id = OBJECT_ID('dbo.danhgia'))
    CREATE UNIQUE INDEX UX_danhgia_khach_magoc_donhang ON dbo.danhgia(makhachhang, magoc, madonhang) WHERE madonhang IS NOT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_danhgia_magoc' AND object_id = OBJECT_ID('dbo.danhgia'))
    CREATE INDEX IX_danhgia_magoc ON dbo.danhgia(magoc, trangthai) INCLUDE (sosao, ngaydanhgia);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_danhgia_ngay' AND object_id = OBJECT_ID('dbo.danhgia'))
    CREATE INDEX IX_danhgia_ngay ON dbo.danhgia(ngaydanhgia DESC);
GO

-- Optional sample data: retain the module's existing seed behavior, now keyed per order.
INSERT INTO dbo.danhgia (makhachhang, magoc, madonhang, sosao, noidung, trangthai)
SELECT TOP 6 x.makhachhang, x.magoc, x.madonhang,
       CASE x.rn % 3 WHEN 0 THEN NULL ELSE 5 - (x.rn % 3) END,
       CASE x.rn % 3 WHEN 1 THEN NULL
            ELSE N'Áo đẹp, vải mát, đúng mô tả. Giao hàng nhanh.' END,
       1
FROM (
    SELECT t.makhachhang, n.magoc, t.madonhang,
           ROW_NUMBER() OVER (ORDER BY t.madonhang, MIN(t.matrangthai)) AS rn
    FROM dbo.trangthai t
    JOIN dbo.nguoiban n ON n.masanpham = t.masanpham
    JOIN dbo.dangky d ON d.email = t.makhachhang
    WHERE t.tinhtrang = 2 AND n.magoc IS NOT NULL
    GROUP BY t.makhachhang, n.magoc, t.madonhang
) x
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.danhgia g
    WHERE g.makhachhang = x.makhachhang AND g.magoc = x.magoc AND g.madonhang = x.madonhang
);
GO

SELECT * FROM dbo.danhgia;
GO
