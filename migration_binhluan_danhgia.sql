-- Bình luận dưới đánh giá + TRẢ LỜI bình luận của người khác. Chạy lại nhiều lần vẫn an toàn.
-- (BinhLuanDAO cũng tự chạy các lệnh này ở lần dùng đầu tiên nếu tài khoản SQL có quyền CREATE/ALTER.)
USE datn;
GO
IF OBJECT_ID('dbo.danhgia_binhluan', 'U') IS NULL
    CREATE TABLE dbo.danhgia_binhluan (
        mabinhluan INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_danhgia_binhluan PRIMARY KEY,
        madanhgia INT NOT NULL,
        makhachhang NVARCHAR(100) NOT NULL,
        noidung NVARCHAR(500) NOT NULL,
        ngay DATETIME NOT NULL CONSTRAINT DF_danhgia_binhluan_ngay DEFAULT GETDATE(),
        trangthai BIT NOT NULL CONSTRAINT DF_danhgia_binhluan_tt DEFAULT 1,
        CONSTRAINT FK_danhgia_binhluan_danhgia FOREIGN KEY (madanhgia) REFERENCES dbo.danhgia(madanhgia) ON DELETE CASCADE
    );
GO
IF COL_LENGTH('dbo.danhgia_binhluan', 'mabinhluancha') IS NULL
    ALTER TABLE dbo.danhgia_binhluan ADD mabinhluancha INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_danhgia_binhluan_cha' AND parent_object_id = OBJECT_ID('dbo.danhgia_binhluan'))
    ALTER TABLE dbo.danhgia_binhluan ADD CONSTRAINT FK_danhgia_binhluan_cha
        FOREIGN KEY (mabinhluancha) REFERENCES dbo.danhgia_binhluan(mabinhluan);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_danhgia_binhluan_dg' AND object_id = OBJECT_ID('dbo.danhgia_binhluan'))
    CREATE INDEX IX_danhgia_binhluan_dg ON dbo.danhgia_binhluan(madanhgia, trangthai, ngay);
GO
